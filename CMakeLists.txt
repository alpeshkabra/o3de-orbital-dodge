cmake_minimum_required(VERSION 3.24)

include(cmake/EngineFinder.cmake)
o3de_find_engine_path()

project(OrbitalDodgeO3DE)

list(APPEND CMAKE_MODULE_PATH ${LY_ROOT_FOLDER}/cmake)
include(${LY_ROOT_FOLDER}/cmake/O3DE.cmake)

ly_project()
