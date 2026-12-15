using System.Globalization;
using System;

namespace InkReference
{
    public static class Program
    {
        const string Usage = @"Usage:
  ink-reference compile <story.ink> <story.json> [--count-all-visits]
  ink-reference cases <source folder> <output folder>
  ink-reference numbers <output folder> <samples>
  ink-reference tests <tests folder>";

        public static int Main(string[] args)
        {
            // The official runtime prints numbers in the culture of the machine.
            CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
            if (args.Length >= 3 && args[0] == "compile")
                return Cases.CompileFile(args[1], args[2], args.Length > 3 && args[3] == "--count-all-visits");
            if (args.Length == 3 && args[0] == "cases")
                return Cases.Build(args[1], args[2]) > 0 ? 1 : 0;
            if (args.Length == 3 && args[0] == "numbers")
                return Numbers.Build(args[1], int.Parse(args[2]));

            if (args.Length == 2 && args[0] == "tests")
                return TestData.Build(args[1]);

            Console.Error.WriteLine(Usage);
            return 2;
        }
    }
}
