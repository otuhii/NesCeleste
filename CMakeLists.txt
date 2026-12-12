cmake_minimum_required(VERSION 3.20)

project(nesGame NONE)

find_program(CA65 ca65 REQUIRED)
find_program(LD65 ld65 REQUIRED)

set(DEBUG OFF)







set(OBJECT_DIR
    ${CMAKE_BINARY_DIR}/obj
)

set(DEBUG_OUTPUT_DIR
    ${CMAKE_BINARY_DIR}/output
)

file(MAKE_DIRECTORY
    ${OBJECT_DIR}
    ${DEBUG_OUTPUT_DIR}
)

set(SOURCE
    ${CMAKE_SOURCE_DIR}/src/main.s
)

set(MEMORY_LAYOUT
    ${CMAKE_SOURCE_DIR}/src/config/nes.cfg
)

set(OBJECT
    ${OBJECT_DIR}/main.o
)

set(MAP
    ${DEBUG_OUTPUT_DIR}/celeste.map.txt
)

set(LABELS
    ${DEBUG_OUTPUT_DIR}/celeste.labels.txt
)

set(DEBUG_FILE
    ${DEBUG_OUTPUT_DIR}/celeste.dbg
)



if (DEBUG)
    set (ROM 
        ${DEBUG_OUTPUT_DIR}/celeste.nes
    )
    set (LINK_COMMENT 
        "Output files in ${DEBUG_OUTPUT_DIR}"
    )

else()
    set(ROM
        ${CMAKE_HOME_DIRECTORY}/celeste.nes
    )

    set (LINK_COMMENT
        "Output files in current directory"
    )
endif()



add_custom_command(
    OUTPUT ${OBJECT}

    COMMAND
        ${CA65}
        ${SOURCE}
        -g
        -o ${OBJECT}

    DEPENDS
        ${SOURCE}

    COMMENT "Assembling main.s"
)

add_custom_command(
    OUTPUT ${ROM}

    BYPRODUCTS
        ${MAP}
        ${LABELS}
        ${DEBUG_FILE}

    COMMAND
        ${LD65}
        ${OBJECT}
        -C ${MEMORY_LAYOUT}
        -o ${ROM}
        -m ${MAP}
        -Ln ${LABELS}
        --dbgfile ${DEBUG_FILE}

    DEPENDS
        ${OBJECT}
        ${MEMORY_LAYOUT}

    COMMENT "${LINK_COMMENT}"
)

add_custom_target(
    game ALL
    DEPENDS ${ROM}
)
