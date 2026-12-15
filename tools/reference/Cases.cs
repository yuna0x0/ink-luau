using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text;
using Ink;
using Ink.Runtime;
using Path = System.IO.Path;

namespace InkReference
{
    // Compiles stories with the official compiler and records what the official
    // runtime does with them. tests/trace.luau does the same with the port, so
    // the two records can be compared as text.
    public static class Cases
    {
        const int MaxTurns = 20;
        const int MaxLines = 400;

        class FileHandler : IFileHandler
        {
            readonly string _folder;
            public FileHandler(string folder) { _folder = folder; }
            public string ResolveInkFilename(string includeName) { return Path.Combine(_folder, includeName); }
            public string LoadInkFileContents(string fullFilename) { return File.ReadAllText(fullFilename); }
        }

        public static string Compile(string inkPath, bool countAllVisits, out List<string> errors)
        {
            return CompileStory(inkPath, countAllVisits, out errors)?.ToJson();
        }

        static Story CompileStory(string inkPath, bool countAllVisits, out List<string> errors)
        {
            var messages = new List<string>();
            errors = messages;
            var compiler = new Compiler(File.ReadAllText(inkPath), new Compiler.Options {
                countAllVisits = countAllVisits,
                sourceFilename = Path.GetFileName(inkPath),
                fileHandler = new FileHandler(Path.GetDirectoryName(Path.GetFullPath(inkPath))),
                errorHandler = (message, type) => { if (type == ErrorType.Error) messages.Add(message); }
            });
            var story = compiler.Compile();
            return messages.Count > 0 ? null : story;
        }

        public static int CompileFile(string inkPath, string jsonPath, bool countAllVisits)
        {
            var json = Compile(inkPath, countAllVisits, out var errors);
            foreach (var error in errors) Console.Error.WriteLine(error);
            if (json == null) return 1;
            File.WriteAllText(jsonPath, json);
            return 0;
        }

        // Returns the number of cases that could not be compiled.
        // Every folder in the source folder is one case. It has either story.ink
        // or story.json, and optionally input.txt with one choice per line,
        // counted from 1, or a file named count-all-visits.
        // A folder with a file named skip is left out: an endless recursion ends the
        // process of the official runtime, so it cannot be recorded.
        public static int Build(string source, string output)
        {
            int written = 0, skipped = 0;
            foreach (var folder in Directory.GetDirectories(source).OrderBy(f => f, StringComparer.Ordinal)) {
                var name = Path.GetFileName(folder);
                if (File.Exists(Path.Combine(folder, "skip"))) continue;
                string json;
                try {
                    var inkPath = Path.Combine(folder, "story.ink");
                    json = File.Exists(inkPath)
                        ? Compile(inkPath, File.Exists(Path.Combine(folder, "count-all-visits")), out _)
                        : File.ReadAllText(Path.Combine(folder, "story.json")).TrimStart('\uFEFF');
                } catch (Exception exception) {
                    Console.Error.WriteLine(name + ": " + exception.Message);
                    json = null;
                }
                if (json == null) {
                    Console.Error.WriteLine("Skipped " + name + ": does not compile");
                    skipped++;
                    continue;
                }

                var input = new List<int>();
                var inputPath = Path.Combine(folder, "input.txt");
                if (File.Exists(inputPath))
                    foreach (var line in File.ReadAllLines(inputPath))
                        if (int.TryParse(line.Trim(), out var choice)) input.Add(choice);

                var target = Path.Combine(output, name);
                Directory.CreateDirectory(target);
                File.WriteAllText(Path.Combine(target, "story.json"), json);
                File.WriteAllText(Path.Combine(target, "input.txt"), string.Join(" ", input));
                File.WriteAllText(Path.Combine(target, "expected.txt"), Record(() => new Story(json), input));
                written++;
            }
            Console.WriteLine(written + " cases written, " + skipped + " skipped");
            return skipped;
        }

        static string Quote(string text)
        {
            return "\"" + text.Replace("\\", "\\\\").Replace("\n", "\\n").Replace("\t", "\\t").Replace("\"", "\\\"") + "\"";
        }

        public static string RecordSource(string path, bool visits, List<int> input)
        {
            return Record(() => CompileStory(path, visits, out var errors)
                ?? throw new Exception(string.Join("\n", errors)), input);
        }

        static string Record(Func<Story> newStory, List<int> input)
        {
            var record = new StringBuilder();
            Story story;
            try {
                story = newStory();
            } catch (Exception) {
                return "does not load\n";
            }
            record.Append("story ").Append(story.ToJson()).Append('\n');
            if (story.globalTags != null)
                record.Append("global tags ").Append(string.Join(" ", story.globalTags.Select(Quote))).Append('\n');

            record.Append("outline ").Append(Checksum(story.BuildStringOfHierarchy())).Append('\n');

            // First with the given choices, then twice with generated ones. In the
            // last run the state is saved and loaded at every turn.
            Run(record, story, input, 1, false);
            Run(record, newStory(), new List<int>(), 2, false);
            Run(record, newStory(), input, 3, true);
            RunFunctions(record, newStory());
            return record.ToString();
        }

        // Calls the functions f0, f1 and so on, for stories that have them.
        static void RunFunctions(StringBuilder record, Story story)
        {
            story.onError += (message, type) => record.Append(type).Append(' ').Append(Quote(message)).Append('\n');
            for (int i = 0; story.HasFunction("f" + i); i++) {
                story.ResetState();
                story.state.storySeed = i;
                record.Append("f").Append(i).Append(' ');
                var position = record.Length;
                try {
                    story.EvaluateFunction("f" + i, out var text);
                    record.Insert(position, Quote(text) + "\n");
                } catch (Exception) {
                    record.Insert(position, "exception\n");
                }
            }
        }

        static long Checksum(string text)
        {
            if (Environment.GetEnvironmentVariable("INK_OUTLINES") != null) Console.WriteLine(text);
            long sum = 0;
            foreach (var value in Encoding.UTF8.GetBytes(text)) sum = (sum * 31 + value) % 2147483647;
            return sum;
        }

        static void Run(StringBuilder record, Story story, List<int> input, int seed, bool reload)
        {
            record.Append("run ").Append(seed).Append('\n');
            story.allowExternalFunctionFallbacks = true;
            story.state.storySeed = seed;
            story.onError += (message, type) => record.Append(type).Append(' ').Append(Quote(message)).Append('\n');

            int random = seed, lines = 0;
            try {
                for (int turn = 0; turn < MaxTurns; turn++) {
                    while (story.canContinue && lines++ < MaxLines) {
                        var text = story.Continue();
                        record.Append("text ").Append(Quote(text)).Append('\n');
                        if (story.currentTags.Count > 0)
                            record.Append("tags ").Append(string.Join(" ", story.currentTags.Select(Quote))).Append('\n');
                    }

                    var choices = story.currentChoices;
                    foreach (var choice in choices) {
                        record.Append("choice ").Append(Quote(choice.text));
                        if (choice.tags != null)
                            record.Append(" tags ").Append(string.Join(" ", choice.tags.Select(Quote)));
                        record.Append('\n');
                    }

                    var saved = story.state.ToJson();
                    record.Append("state ").Append(saved).Append('\n');
                    if (reload) {
                        story.state.LoadJson(saved);
                        choices = story.currentChoices;
                    }
                    if (choices.Count == 0 || lines > MaxLines) break;

                    random = (random * 171 + 11213) % 53125;
                    var index = turn < input.Count ? input[turn] - 1 : random % choices.Count;
                    if (index < 0 || index >= choices.Count) index = random % choices.Count;
                    record.Append("choose ").Append((index + 1).ToString(CultureInfo.InvariantCulture)).Append('\n');
                    story.ChooseChoiceIndex(index);
                }
            } catch (Exception) {
                record.Append("exception\n");
            }
        }
    }
}
