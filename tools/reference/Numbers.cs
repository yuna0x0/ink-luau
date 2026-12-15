using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;

namespace InkReference
{
    // Writes what .NET does with the numbers ink uses: 32-bit integers, 32-bit
    // floats, seeded System.Random and the string order used to sort lists.
    // Floats are written as the hexadecimal bits of the value, so that nothing
    // is lost in printing.
    public static class Numbers
    {
        static string Bits(float value)
        {
            // Every NaN is written the same way.
            return float.IsNaN(value) ? "nan" : BitConverter.SingleToUInt32Bits(value).ToString("x8");
        }

        static string Try(Func<int> operation)
        {
            try { return operation().ToString(CultureInfo.InvariantCulture); }
            catch (ArithmeticException) { return "error"; }
        }

        public static int Build(string folder, int samples)
        {
            Directory.CreateDirectory(folder);
            var random = new Random(20261216);

            var floats = new List<float> {
                0f, -0f, 1f, -1f, 0.1f, 1f / 3f, 2.3333333f, 3.14159f, 1.5f, 0.5f, 100f, 1e-5f, 1e-4f, 123456.789f,
                float.MaxValue, float.MinValue, float.Epsilon, float.NaN, float.PositiveInfinity, float.NegativeInfinity,
                16777216f, 16777217f, 2147483647f, -2147483648f, 2147483520f, 4294967296f, 1234567f, 12345678f, 123456789f
            };
            for (int exponent = -149; exponent <= 127; exponent++) {
                var power = (float)Math.Pow(2, exponent);
                floats.Add(power);
                floats.Add(MathF.BitIncrement(power));
                floats.Add(MathF.BitDecrement(power));
            }
            for (int exponent = -45; exponent <= 38; exponent++)
                floats.Add(float.Parse("1E" + exponent, CultureInfo.InvariantCulture));
            for (int i = 0; i < samples; i++)
                floats.Add(BitConverter.Int32BitsToSingle(random.Next(int.MinValue, int.MaxValue)));
            for (int i = 0; i < samples; i++)
                floats.Add((float)Math.Round(random.NextDouble() * 1000 - 500, random.Next(0, 5)));

            // bits, text, value cast to int
            File.WriteAllLines(Path.Combine(folder, "floats.txt"), floats.Select(f =>
                Bits(f) + " " + f.ToString(CultureInfo.InvariantCulture) + " " + (int)f));

            // left, right, then + - * / % pow
            var lines = new List<string>();
            for (int i = 0; i < samples; i++) {
                var x = floats[random.Next(floats.Count)];
                var y = floats[random.Next(floats.Count)];
                lines.Add(string.Join(" ", new[] {
                    x, y, x + y, x - y, x * y, x / y, x % y, (float)Math.Pow(x, y), Math.Max(x, y), Math.Min(x, y),
                    (float)Math.Floor(x), (float)Math.Ceiling(x)
                }.Select(Bits)));
            }
            File.WriteAllLines(Path.Combine(folder, "float-operations.txt"), lines);

            // left, right, then + - * / % and pow as float bits
            var ints = new List<int> { 0, 1, -1, 2, -2, 3, 7, -7, 10, 65535, 65536, 46341, int.MaxValue, int.MinValue, int.MaxValue - 1 };
            for (int i = 0; i < samples; i++)
                ints.Add(i % 2 == 0 ? random.Next(int.MinValue, int.MaxValue) : random.Next(-100, 100));
            lines = new List<string>();
            foreach (var x in ints.Take(15)) foreach (var y in ints.Take(15)) lines.Add(IntLine(x, y));
            for (int i = 0; i < samples; i++)
                lines.Add(IntLine(ints[random.Next(ints.Count)], ints[random.Next(ints.Count)]));
            File.WriteAllLines(Path.Combine(folder, "int-operations.txt"), lines);

            // seed, then the 1st, 2nd, 3rd, 34th, 35th, 55th, 56th and 120th results of Next()
            lines = new List<string>();
            foreach (var seed in ints) {
                var generator = new Random(seed);
                var wanted = new HashSet<int> { 1, 2, 3, 34, 35, 55, 56, 120 };
                var results = new List<string> { seed.ToString(CultureInfo.InvariantCulture) };
                for (int i = 1; i <= 120; i++) {
                    var next = generator.Next();
                    if (wanted.Contains(i)) results.Add(next.ToString(CultureInfo.InvariantCulture));
                }
                lines.Add(string.Join(" ", results));
            }
            File.WriteAllLines(Path.Combine(folder, "random.txt"), lines);

            // Names in the order of string.CompareTo
            var names = new List<string> {
                "a", "A", "b", "B", "ab", "aB", "Ab", "AB", "a_b", "a1", "a10", "a2", "_a", "Z", "z", "_", "__", "a_", "A_", "1a",
                "list", "List", "list_one", "listOne", "ListOne", "listone", "list1", "list_1", "é", "e", "f", "É", "я", "Я", "a_B", "aZ", "Aa", "aA"
            };
            names.Sort((x, y) => x.CompareTo(y));
            File.WriteAllLines(Path.Combine(folder, "names.txt"), names);
            return 0;
        }

        static string IntLine(int x, int y)
        {
            return string.Join(" ", new[] {
                x.ToString(CultureInfo.InvariantCulture), y.ToString(CultureInfo.InvariantCulture),
                unchecked(x + y).ToString(CultureInfo.InvariantCulture),
                unchecked(x - y).ToString(CultureInfo.InvariantCulture),
                unchecked(x * y).ToString(CultureInfo.InvariantCulture),
                Try(() => x / y), Try(() => x % y), Bits((float)Math.Pow(x, y))
            });
        }
    }
}
