using System;
using System.IO;
using System.Reactive.Threading.Tasks;
using System.Threading.Tasks;
using Microsoft.Boogie;
using Microsoft.Boogie.SMTLib;
using NUnit.Framework;

namespace ExecutionEngineTests;

[TestFixture]
public class SolverErrorsTest
{
  private static async Task<IVerificationTask> TaskFor(params string[] arguments)
  {
    Parser.Parse("procedure P(x: int) { assert x == x; }", "fakeFilename", out var program);
    var options = CommandLineOptions.FromArguments(TextWriter.Null, arguments);
    var engine = ExecutionEngine.CreateWithoutSharedCache(options);
    return (await engine.GetVerificationTasks(program))[0];
  }

  [Test]
  public async Task AnErrorTheSolverReportsDuringACheckIsPartOfItsResult()
  {
    var task = await TaskFor("/proverOpt:O:smt.bogus=1");
    var result = ((Completed)await task.TryRun()!.ToTask()).Result;
    Assert.AreEqual(SolverOutcome.Undetermined, result.Outcome);
    Assert.That(result.SolverErrors, Has.Some.Contains("unknown parameter 'bogus'"));
  }

  [Test]
  public async Task AnErrorADeadSolverReportedIsPartOfTheException()
  {
    if (OperatingSystem.IsWindows())
    {
      Assert.Ignore("The solver is a shell script.");
    }

    // Ends its output before it says why it fails.
    var solver = Path.Combine(Path.GetTempPath(), Path.GetRandomFileName() + ".sh");
    await File.WriteAllTextAsync(solver, "#!/bin/sh\nexec 1>&-\necho 'fatal error: cannot continue' >&2\nexit 1\n");
    File.SetUnixFileMode(solver, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
    try
    {
      var task = await TaskFor("/proverOpt:PROVER_PATH=" + solver);
      var exception = Assert.ThrowsAsync<ProverDiedException>(async () => await task.TryRun()!.ToTask());
      Assert.That(exception!.SolverErrors, Has.Some.Contains("fatal error: cannot continue"));
    }
    finally
    {
      File.Delete(solver);
    }
  }
}
