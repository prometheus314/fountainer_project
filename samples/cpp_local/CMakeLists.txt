# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Melowsyne Unipessoal Lda
# Author: Sascha G. Eurich <se@melowsyne.com>
#
# Beispiel- und Lastprogramme auf der Public API des fountainer_client_framework.
# Das Framework wird als Unterprojekt eingebunden (EXCLUDE_FROM_ALL: nur die
# Bibliotheken werden gebaut, nicht dessen Tests/Beispiele).
#
#   cmake -S . -B build -DFOUNTAINER_FRAMEWORK_DIR=/pfad/zum/fountainer_client_framework
#   cmake --build build --target local_access stress_local
cmake_minimum_required(VERSION 3.20)
project(fountainer_samples LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(FOUNTAINER_FRAMEWORK_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../../fountainer_client_framework"
    CACHE PATH "Quellordner des fountainer_client_framework")
set(FOUNTAINER_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
add_subdirectory(${FOUNTAINER_FRAMEWORK_DIR} framework EXCLUDE_FROM_ALL)

add_executable(local_access local_access.cpp)
target_link_libraries(local_access PRIVATE fountainer::client)

add_executable(stress_local stress_local.cpp)
target_link_libraries(stress_local PRIVATE fountainer::client)
