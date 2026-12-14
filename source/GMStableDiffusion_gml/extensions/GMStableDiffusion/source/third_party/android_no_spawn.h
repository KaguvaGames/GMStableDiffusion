// posix_spawn came with Android 9; the extension starts no programs, so these only have to exist
#pragma once
#include <errno.h>
#include <spawn.h>
template <class... Any> static inline int gmsd_no_spawn(const Any&...) { return ENOSYS; }
#define posix_spawn gmsd_no_spawn
#define posix_spawnp gmsd_no_spawn
#define posix_spawn_file_actions_init gmsd_no_spawn
#define posix_spawn_file_actions_destroy gmsd_no_spawn
#define posix_spawn_file_actions_addopen gmsd_no_spawn
#define posix_spawn_file_actions_addclose gmsd_no_spawn
#define posix_spawn_file_actions_adddup2 gmsd_no_spawn
