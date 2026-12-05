function(ipponboard_check_version_script script display_version_result)
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${script}")
    get_filename_component(script_name "${script}" NAME)

    set(numeric_components "")
    foreach(component IN ITEMS 1 2 3)
        file(STRINGS "${script}" assignment REGEX "^(SET )?VER${component}=")
        if(NOT assignment MATCHES "^(SET )?VER${component}=([0-9]+)$")
            message(FATAL_ERROR "${script_name} expected one VER${component} assignment with a numeric value.")
        endif()
        list(APPEND numeric_components "${CMAKE_MATCH_2}")
    endforeach()
    list(JOIN numeric_components "." numeric_version)
    if(NOT numeric_version VERSION_EQUAL PROJECT_VERSION)
        message(FATAL_ERROR
            "The numeric version in ${script_name} is ${numeric_version}, but CMake declares ${PROJECT_VERSION}."
        )
    endif()

    file(STRINGS "${script}" assignment REGEX "^(SET \")?DISPLAY_VERSION=")
    if(NOT assignment MATCHES "^(SET \"DISPLAY_VERSION=|DISPLAY_VERSION=\")([^\"]+)\"$")
        message(FATAL_ERROR "${script_name} expected one quoted DISPLAY_VERSION assignment.")
    endif()
    set(display_version "${CMAKE_MATCH_2}")

    # A two-component label may omit a zero patch.
    if(NOT display_version MATCHES "^([0-9]+\\.[0-9]+(\\.[0-9]+)?)(-[0-9A-Za-z][0-9A-Za-z.-]*)?$")
        message(FATAL_ERROR "The display version ${display_version} in ${script_name} is invalid.")
    endif()
    if(NOT CMAKE_MATCH_1 VERSION_EQUAL numeric_version)
        message(FATAL_ERROR
            "The display version ${display_version} in ${script_name} has a different numeric version than ${numeric_version}."
        )
    endif()
    set("${display_version_result}" "${display_version}" PARENT_SCOPE)
endfunction()

ipponboard_check_version_script("${PROJECT_SOURCE_DIR}/scripts/create-versioninfo.cmd" windows_display_version)
ipponboard_check_version_script("${PROJECT_SOURCE_DIR}/scripts/create-versioninfo.sh" bash_display_version)
if(NOT windows_display_version STREQUAL bash_display_version)
    message(FATAL_ERROR
        "The version generators' display versions differ. "
        "Windows declares ${windows_display_version} and Bash declares ${bash_display_version}."
    )
endif()
