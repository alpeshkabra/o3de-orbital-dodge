# Script-only O3DE projects must set this before project() so O3DE can use
# its null compiler path and prebuilt launcher flow.
set_property(GLOBAL PROPERTY O3DE_SCRIPT_ONLY TRUE)

function(o3de_find_engine_path)
    set(project_root "${CMAKE_CURRENT_FUNCTION_LIST_DIR}/..")

    if(DEFINED O3DE_ENGINE_PATH)
        set(candidate_engine_path "${O3DE_ENGINE_PATH}")
    elseif(DEFINED ENV{O3DE_ENGINE_PATH})
        set(candidate_engine_path "$ENV{O3DE_ENGINE_PATH}")
    elseif(EXISTS "${project_root}/../o3de/engine.json")
        set(candidate_engine_path "${project_root}/../o3de")
    elseif(EXISTS "${project_root}/../../o3de/engine.json")
        set(candidate_engine_path "${project_root}/../../o3de")
    else()
        set(candidate_engine_path "")
    endif()

    file(TO_CMAKE_PATH "${candidate_engine_path}" candidate_engine_path)

    if(NOT candidate_engine_path OR NOT EXISTS "${candidate_engine_path}/engine.json")
        message(FATAL_ERROR "Set -DO3DE_ENGINE_PATH=<path-to-o3de> or O3DE_ENGINE_PATH before configuring OrbitalDodgeO3DE.")
    endif()

    set(LY_ROOT_FOLDER "${candidate_engine_path}" CACHE PATH "O3DE engine root")
    set(LY_ROOT_FOLDER "${candidate_engine_path}" PARENT_SCOPE)
endfunction()
