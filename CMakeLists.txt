cmake_minimum_required(VERSION 3.20)
project(aoc2026 C ASM_NASM)   # C is only used as the linker driver (gcc + libc)

set(CMAKE_ASM_NASM_OBJECT_FORMAT elf64)
set(CMAKE_ASM_NASM_FLAGS_DEBUG "-g -F dwarf")
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Debug)
endif()

# --- shared code -------------------------------------------------------------
file(GLOB COMMON_SRC CONFIGURE_DEPENDS ${CMAKE_SOURCE_DIR}/common/*.asm)
add_library(common STATIC ${COMMON_SRC})
target_include_directories(common PUBLIC ${CMAKE_SOURCE_DIR}/common)

# --- one executable per dayXX/ folder -----------------------------------------
file(GLOB DAY_DIRS LIST_DIRECTORIES true CONFIGURE_DEPENDS ${CMAKE_SOURCE_DIR}/day*)
foreach(dir ${DAY_DIRS})
  if(NOT IS_DIRECTORY ${dir})
    continue()
  endif()
  get_filename_component(day ${dir} NAME)
  file(GLOB SRC CONFIGURE_DEPENDS ${dir}/*.asm)
  if(NOT SRC)
    continue()
  endif()

  add_executable(${day} ${SRC})
  # Absolute path of the day's input file, so the binary finds it no matter
  # which working directory it is started from.
  target_compile_definitions(${day} PRIVATE "INPUT_PATH=\"${dir}/input.txt\"")
  target_link_libraries(${day} PRIVATE common)
  set_target_properties(${day} PROPERTIES LINKER_LANGUAGE C)
  # Non-PIE: allows absolute addressing like [table + rcx*8] and plain `call printf`.
  target_link_options(${day} PRIVATE -no-pie)
endforeach()
