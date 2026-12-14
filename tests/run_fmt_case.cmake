# Drives `oskel-fmt` end to end: a messy file must be reported by --check, then
# formatted to the expected bytes, then reported clean, and a second run must be
# a no-op. The C++ `format_test` covers the layout rules; this covers the CLI
# contract (exit codes, in-place write, idempotence).

if(NOT DEFINED OSKEL_FMT OR NOT DEFINED SOURCE_DIR OR NOT DEFINED WORK_DIR)
  message(FATAL_ERROR "run_fmt_case.cmake: OSKEL_FMT, SOURCE_DIR and WORK_DIR are required")
endif()

file(MAKE_DIRECTORY "${WORK_DIR}")
set(target "${WORK_DIR}/messy.oskl")
configure_file("${SOURCE_DIR}/messy.oskl" "${target}" COPYONLY)

execute_process(COMMAND "${OSKEL_FMT}" --check "${target}" RESULT_VARIABLE before)
if(NOT before EQUAL 1)
  message(FATAL_ERROR "oskel-fmt --check on a messy file exited ${before}, expected 1")
endif()

execute_process(COMMAND "${OSKEL_FMT}" "${target}" RESULT_VARIABLE formatted)
if(NOT formatted EQUAL 0)
  message(FATAL_ERROR "oskel-fmt exited ${formatted}, expected 0")
endif()

# `oskel-fmt` always writes LF, while a Windows checkout may materialize the
# fixtures with CRLF; compare the line content, not the checkout's endings.
file(READ "${target}" actual)
file(READ "${SOURCE_DIR}/expected.oskl" expected)
string(REPLACE "\r\n" "\n" actual "${actual}")
string(REPLACE "\r\n" "\n" expected "${expected}")
if(NOT actual STREQUAL expected)
  message(FATAL_ERROR "oskel-fmt output differs from tests/fmt/expected.oskl")
endif()

execute_process(COMMAND "${OSKEL_FMT}" --check "${target}" RESULT_VARIABLE after)
if(NOT after EQUAL 0)
  message(FATAL_ERROR "oskel-fmt --check after formatting exited ${after}, expected 0")
endif()

file(READ "${target}" once)
execute_process(COMMAND "${OSKEL_FMT}" "${target}" RESULT_VARIABLE second)
if(NOT second EQUAL 0)
  message(FATAL_ERROR "second oskel-fmt run exited ${second}, expected 0")
endif()
file(READ "${target}" twice)
if(NOT once STREQUAL twice)
  message(FATAL_ERROR "oskel-fmt is not idempotent")
endif()

# `oskel fmt` is the same command line behind a subcommand; run the contract
# through it too, so the two entry points cannot drift.
if(DEFINED OSKEL)
  set(sub_target "${WORK_DIR}/subcommand.oskl")
  configure_file("${SOURCE_DIR}/messy.oskl" "${sub_target}" COPYONLY)

  execute_process(COMMAND "${OSKEL}" fmt --check "${sub_target}" RESULT_VARIABLE sub_before)
  if(NOT sub_before EQUAL 1)
    message(FATAL_ERROR "oskel fmt --check on a messy file exited ${sub_before}, expected 1")
  endif()

  execute_process(COMMAND "${OSKEL}" fmt "${sub_target}" RESULT_VARIABLE sub_formatted)
  if(NOT sub_formatted EQUAL 0)
    message(FATAL_ERROR "oskel fmt exited ${sub_formatted}, expected 0")
  endif()

  file(READ "${sub_target}" sub_actual)
  file(READ "${SOURCE_DIR}/expected.oskl" sub_expected)
  string(REPLACE "\r\n" "\n" sub_actual "${sub_actual}")
  string(REPLACE "\r\n" "\n" sub_expected "${sub_expected}")
  if(NOT sub_actual STREQUAL sub_expected)
    message(FATAL_ERROR "oskel fmt output differs from tests/fmt/expected.oskl")
  endif()

  execute_process(COMMAND "${OSKEL}" fmt --check "${sub_target}" RESULT_VARIABLE sub_after)
  if(NOT sub_after EQUAL 0)
    message(FATAL_ERROR "oskel fmt --check after formatting exited ${sub_after}, expected 0")
  endif()
endif()

# A directory stands for every .oskl below it, and the walk must skip the
# generated trees: `build` inside the fixture is the one that proves it, because
# formatting it would rewrite a file the next build discards.
set(tree "${WORK_DIR}/tree")
file(MAKE_DIRECTORY "${tree}/nested" "${tree}/build")
configure_file("${SOURCE_DIR}/messy.oskl" "${tree}/a.oskl" COPYONLY)
configure_file("${SOURCE_DIR}/messy.oskl" "${tree}/nested/b.oskl" COPYONLY)
configure_file("${SOURCE_DIR}/messy.oskl" "${tree}/build/skipped.oskl" COPYONLY)
file(WRITE "${tree}/notes.txt" "not an Oskel source\n")

execute_process(COMMAND "${OSKEL_FMT}" --check "${tree}"
                RESULT_VARIABLE tree_before OUTPUT_VARIABLE tree_list)
if(NOT tree_before EQUAL 1)
  message(FATAL_ERROR "oskel-fmt --check on a directory exited ${tree_before}, expected 1")
endif()
string(FIND "${tree_list}" "nested" nested_found)
if(nested_found EQUAL -1)
  message(FATAL_ERROR "oskel-fmt --check on a directory missed a nested file:\n${tree_list}")
endif()
string(FIND "${tree_list}" "skipped.oskl" skipped_found)
if(NOT skipped_found EQUAL -1)
  message(FATAL_ERROR "oskel-fmt walked a build/ directory:\n${tree_list}")
endif()

execute_process(COMMAND "${OSKEL_FMT}" "${tree}" RESULT_VARIABLE tree_format)
if(NOT tree_format EQUAL 0)
  message(FATAL_ERROR "oskel-fmt on a directory exited ${tree_format}, expected 0")
endif()
execute_process(COMMAND "${OSKEL_FMT}" --check "${tree}" RESULT_VARIABLE tree_after)
if(NOT tree_after EQUAL 0)
  message(FATAL_ERROR "oskel-fmt --check on a formatted directory exited ${tree_after}, expected 0")
endif()

# A directory with no .oskl file has nothing to report, while a path that does
# not exist is a usage error -- and must never reach an uncaught exception.
file(MAKE_DIRECTORY "${WORK_DIR}/empty")
execute_process(COMMAND "${OSKEL_FMT}" --check "${WORK_DIR}/empty" RESULT_VARIABLE empty_check)
if(NOT empty_check EQUAL 0)
  message(FATAL_ERROR "oskel-fmt --check on an empty directory exited ${empty_check}, expected 0")
endif()
execute_process(COMMAND "${OSKEL_FMT}" --check "${WORK_DIR}/missing"
                RESULT_VARIABLE missing_check ERROR_VARIABLE missing_error)
if(NOT missing_check EQUAL 2)
  message(FATAL_ERROR "oskel-fmt on a missing path exited ${missing_check}, expected 2")
endif()
string(FIND "${missing_error}" "cannot read" missing_message)
if(missing_message EQUAL -1)
  message(FATAL_ERROR "oskel-fmt did not explain the missing path:\n${missing_error}")
endif()

message(STATUS "oskel-fmt: --check, rewrite and idempotence are correct")
