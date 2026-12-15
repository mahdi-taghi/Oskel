#pragma once

#include <exception>
#include <string>
#include <vector>

/** One entry of a runtime error's call stack. */
struct Frame {
  std::string function;
  int line = 0;
  int col = 0;
};

/**
 * A lexical or syntactic error.
 *
 * The CLI reports `message` at `line`/`col` and exits with the compile-error
 * status; a tool may catch it and keep going.
 */
struct CompileError : std::exception {
  CompileError() = default;
  CompileError(std::string errorMessage, int errorLine, int errorCol)
      : message(std::move(errorMessage)), line(errorLine), col(errorCol) {}
  CompileError(std::string errorMessage, int errorLine, int errorCol, std::string errorCode)
      : message(std::move(errorMessage)),
        line(errorLine),
        col(errorCol),
        code(std::move(errorCode)) {}

  std::string message;
  int line = 1;
  int col = 1;
  // A stable identifier for the diagnostic kind (empty when uncoded), so a
  // tool classifies it without matching the message text.
  std::string code;

  const char* what() const noexcept override { return message.c_str(); }
};

/**
 * A non-fatal diagnostic raised while compiling.
 *
 * Warnings never stop the compilation: they are collected so the CLI can print
 * them and the program still runs. A hard error would violate the §4.6
 * principle that inference never rejects a program that would have run.
 */
struct Warning {
  std::string message;
  int line = 1;
  int col = 1;
  // A stable identifier for the warning kind (empty when uncoded), so a tool
  // can suppress or classify it without matching the message text.
  std::string code;
};

/**
 * A runtime error raised while a program runs.
 *
 * `stack` holds the call frames innermost first, which is what the VM prints
 * under `stack trace:`; `pcall` catches the error value built from `message`.
 */
struct RuntimeError : std::exception {
  RuntimeError() = default;
  explicit RuntimeError(std::string errorMessage) : message(std::move(errorMessage)) {}

  // The trace is captured at raise time (the stack unwinds before it is
  // printed) but bounded: `stackDepth` is the real depth, and `stack` holds
  // every frame when the depth is at most `kHead + kTail`, otherwise the
  // outermost `kHead` frames (outermost first) followed by the innermost
  // `kTail` (innermost first). Copying the whole vector on every raise was
  // O(depth) for a trace the printer only ever shows as a bounded head and tail.
  static constexpr std::size_t kHead = 10;
  static constexpr std::size_t kTail = 10;

  std::string message;
  int line = 1;
  int col = 1;
  std::size_t stackDepth = 0;
  std::vector<Frame> stack;

  const char* what() const noexcept override { return message.c_str(); }
};
