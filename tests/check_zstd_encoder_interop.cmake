# Runs the `std.zstd` encoder against Python's `zstandard`. Skipped when the
# module or Python is absent.
find_package(Python3 COMPONENTS Interpreter)
if(NOT Python3_Interpreter_FOUND)
  message(STATUS "check_zstd_encoder_interop: Python3 is absent; skipping")
  return()
endif()
execute_process(
  COMMAND "${Python3_EXECUTABLE}" "${OSKEL_CHECK}" "${OSKEL_EXE}" "${OSKEL_SCRIPT}"
  RESULT_VARIABLE status)
if(NOT status EQUAL 0)
  message(FATAL_ERROR "check_zstd_encoder_interop: the cross-check failed")
endif()
