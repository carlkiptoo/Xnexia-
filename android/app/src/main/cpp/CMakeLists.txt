cmake_minimum_required(VERSION 3.10.2)
project("snake_flutter")

add_library(
    snake_engine
    SHARED
        ${CMAKE_SOURCE_DIR}/../../../../../native/snake_engine.c
)

find_library(
    log-lib
    log
)

target_link_libraries(
    snake_engine
    ${log-lib}
)