using System.Collections.Concurrent;
using System.Collections.Generic;
using Microsoft.Boogie;

namespace VC;

public interface ProofRun {
  string Description { get; }
  
  List<Counterexample> Counterexamples { get; }

  HashSet<TrackedNodeComponent> CoveredElements { get;  }

  /// <summary>
  /// Filled from the solver's error output, which arrives on another thread than the check.
  /// </summary>
  ConcurrentQueue<string> SolverErrors { get; }
}