using System;
using System.Collections.Generic;
using System.Text;
using System.Threading;
using System.Threading.Channels;
using System.Threading.Tasks;
using Microsoft.Boogie;

namespace SMTLib;

public class SExprParser
{
  private int linePos;
  private string currLine;
  private readonly Channel<string> sexpLines = Channel.CreateUnbounded<string>();

  public event Action<string> ErrorHandler;

  public bool EndOfInput { get; private set; }

  public void AddLine(string line)
  {
    sexpLines.Writer.TryWrite(line);
  }

  public void EndInput()
  {
    sexpLines.Writer.TryWrite(null);
  }

  // D4 prototype: the solver's error lines share the channel and are handled by whoever reads.
  public event Action<string> ErrorLine;

  public void AddErrorLine(string line)
  {
    sexpLines.Writer.TryWrite('\u0001' + line);
  }

  public void HandleErrorLines()
  {
    while (sexpLines.Reader.TryPeek(out var line) && line is { Length: > 0 } && line[0] == '\u0001'
           && sexpLines.Reader.TryRead(out line))
    {
      ErrorLine?.Invoke(line.Substring(1));
    }
  }

  async Task<string> ReadLine()
  {
    while (true)
    {
      if (EndOfInput)
      {
        return null;
      }

      var line = await sexpLines.Reader.ReadAsync();
      if (line == null)
      {
        EndOfInput = true;
        HandleErrorLines();
        return null;
      }

      if (line.Length > 0 && line[0] == '\u0001')
      {
        ErrorLine?.Invoke(line.Substring(1));
        continue;
      }

      return line;
    }
  }
  
  async Task<char> SkipWs()
  {
    while (true)
    {
      if (currLine == null)
      {
        currLine = await ReadLine();
        if (currLine == null)
        {
          return '\0';
        }
      }


      while (linePos < currLine.Length && char.IsWhiteSpace(currLine[linePos]))
      {
        linePos++;
      }

      if (linePos < currLine.Length && currLine[linePos] != ';')
      {
        return currLine[linePos];
      }
      else
      {
        currLine = null;
        linePos = 0;
      }
    }
  }

  void Shift()
  {
    linePos++;
  }

  async Task<string> ParseId()
  {
    var sb = new StringBuilder();

    var begin = await SkipWs();

    var quoted = begin == '"' || begin == '|';
    if (quoted)
    {
      Shift();
    }

    while (true)
    {
      if (linePos >= currLine.Length)
      {
        if (quoted)
        {
          do
          {
            sb.Append("\n");
            currLine = await ReadLine();
          } while (currLine == "");
          if (currLine == null)
          {
            break;
          }

          linePos = 0;
        }
        else
        {
          break;
        }
      }

      var c = currLine[linePos++];
      if (quoted && c == begin)
      {
        break;
      }

      if (!quoted && (char.IsWhiteSpace(c) || c == '(' || c == ')'))
      {
        linePos--;
        break;
      }

      if (quoted && c == '\\' && linePos < currLine.Length && currLine[linePos] == '"')
      {
        sb.Append('"');
        linePos++;
        continue;
      }

      sb.Append(c);
    }

    return sb.ToString();
  }

  void ParseError(string msg)
  {
    ErrorHandler?.Invoke(msg);
  }

  public async Task<List<SExpr>> ParseSExprs(bool top)
  {
    var exprs = new List<SExpr>();
    while (true)
    {
      var c = await SkipWs();
      if (c == '\0')
      {
        break;
      }

      if (c == ')')
      {
        if (top)
        {
          ParseError("stray ')'");
        }

        break;
      }

      string id;

      if (c == '(')
      {
        Shift();
        c = await SkipWs();
        if (c == '\0')
        {
          ParseError("expecting something after '('");
          break;
        }
        else if (c == '(')
        {
          id = "";
        }
        else
        {
          id = await ParseId();
        }

        var args = await ParseSExprs(false);

        c = await SkipWs();
        if (c == ')')
        {
          Shift();
        }
        else
        {
          ParseError("unclosed '(" + id + "'");
        }

        exprs.Add(new SExpr(id, args));
      }
      else
      {
        id = await ParseId();
        exprs.Add(new SExpr(id));
      }

      if (top)
      {
        break;
      }
    }

    return exprs;
  }
}