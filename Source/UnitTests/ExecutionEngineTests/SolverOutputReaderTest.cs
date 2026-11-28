using System;
using System.IO;
using System.Runtime.InteropServices;
using Microsoft.Boogie;
using Microsoft.Boogie.SMTLib;
using NUnit.Framework;

namespace ExecutionEngineTests;

[TestFixture]
public class SolverOutputReaderTest {
  /// <summary>
  /// The reader thread cannot let handling a line take the process down, and has to end the parser's input on
  /// its way out: that end is the only thing that wakes a read already waiting for a line, so without it every
  /// later read waits forever and no time limit cuts that short. Verbosity sends each line to the console, so a
  /// console that throws is a handleLine that throws, on the one reader that carries that end.
  ///
  /// The solver answers once and then stays alive, because one that exits would end the input anyway and so
  /// would prove nothing.
  /// </summary>
  [Test]
  [NonParallelizable]
  public void AReaderThatCannotHandleALineStillEndsTheInput() {
    if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows)) {
      Assert.Ignore("needs a shell script for a solver");
    }

    var libOptions = CommandLineOptions.FromArguments(TextWriter.Null);
    var options = new SMTLibSolverOptions(libOptions) {
      ProverPath = AnswersThenStaysAlive(),
      Verbosity = 2
    };

    var console = Console.Out;
    Console.SetOut(new ThrowingWriter());
    SMTLibProcess solver = null;
    try {
      solver = new SMTLibProcess(libOptions, options);
      Assert.ThrowsAsync<ProverDiedException>(() => solver.PingPong());
    } finally {
      Console.SetOut(console);
      solver?.Close();
    }
  }

  private static string AnswersThenStaysAlive() {
    var path = Path.Combine(Path.GetTempPath(), $"answers-then-stays-alive-{Guid.NewGuid():N}.sh");
    File.WriteAllText(path, """
      #!/bin/bash
      echo '(:name "mock")'
      cat > /dev/null
      while kill -0 "$PPID" 2>/dev/null; do sleep 0.1; done
      """);
    File.SetUnixFileMode(path, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
    return path;
  }

  /// <summary>
  /// Fails only on what the output reader writes. Verbosity makes Send write to the console too, on the calling
  /// thread, and failing there would end the test before a line was ever read.
  /// </summary>
  private sealed class ThrowingWriter : TextWriter {
    public override System.Text.Encoding Encoding => System.Text.Encoding.UTF8;

    public override void Write(char value) {
    }

    public override void WriteLine(string value) {
      if (value != null && value.Contains("SMT-OUT")) {
        throw new IOException("the console is gone");
      }
    }
  }
}
