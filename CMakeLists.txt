# Builds SwiftMath as a Swift library for a system image (Buildroot and the
# like), where Swift modules live in the compiler's resource directory and
# programs link them like the system's own libraries, as swift-sprite's CMake
# build expects.
#
# SwiftPM (Package.swift) stays the way to develop and test SwiftMath.
#
#   cmake -G Ninja -B build && cmake --build build && cmake --install build

cmake_minimum_required(VERSION 3.22...4.2)

if(POLICY CMP0157)
  # Swift's new build model: modules are emitted on their own, in parallel.
  cmake_policy(SET CMP0157 NEW)
endif()

project(SwiftMath
  LANGUAGES Swift)

option(BUILD_SHARED_LIBS "Build shared libraries" ON)

set(CMAKE_Swift_LANGUAGE_VERSION 6)
set(CMAKE_Swift_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/swift)

# The Swift resource directory's name for the system: `linux`.
if(NOT SWIFT_SYSTEM_NAME)
  string(TOLOWER "${CMAKE_SYSTEM_NAME}" SWIFT_SYSTEM_NAME)
endif()

# The directory of the resource directory that holds modules for the target's
# architecture. When cross compiling, set this (or CMAKE_SYSTEM_PROCESSOR) to
# the target's.
if(NOT SWIFT_SYSTEM_ARCH)
  set(SWIFT_SYSTEM_ARCH "${CMAKE_SYSTEM_PROCESSOR}")
endif()

set(SWIFT_MATH_INSTALL_LIBDIR "lib/swift/${SWIFT_SYSTEM_NAME}" CACHE STRING
  "Where the library installs, under the prefix")
set(SWIFT_MATH_INSTALL_SWIFTMODULEDIR "${SWIFT_MATH_INSTALL_LIBDIR}/${SWIFT_SYSTEM_ARCH}" CACHE STRING
  "Where the Swift module installs, under the prefix")

file(GLOB_RECURSE sources CONFIGURE_DEPENDS
  ${PROJECT_SOURCE_DIR}/Sources/SwiftMath/*.swift)
add_library(SwiftMath ${sources})

set_target_properties(SwiftMath PROPERTIES
  INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_Swift_MODULE_DIRECTORY})

install(TARGETS SwiftMath
  ARCHIVE DESTINATION ${SWIFT_MATH_INSTALL_LIBDIR}
  LIBRARY DESTINATION ${SWIFT_MATH_INSTALL_LIBDIR}
  RUNTIME DESTINATION bin)
install(FILES
    ${CMAKE_Swift_MODULE_DIRECTORY}/SwiftMath.swiftmodule
    ${CMAKE_Swift_MODULE_DIRECTORY}/SwiftMath.swiftdoc
  DESTINATION ${SWIFT_MATH_INSTALL_SWIFTMODULEDIR}
  OPTIONAL)
