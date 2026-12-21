#include <sys/stat.h>

#include <initializer_list>

#include <glib.h>
#include <glib/gstdio.h>

#include "my_application.h"

// Every file and folder this app creates is its owner's alone (0600 / 0700),
// and the folder that holds its data is closed to other users even when an
// earlier build made it with the default permissions: the metadata database
// and hand-off copies must not be readable by other accounts on a shared
// machine (security analysis round 1, 2026-12-21).
static void keep_data_private() {
  umask(077);
  const char* data_home = g_get_user_data_dir();
  for (const char* name : {APPLICATION_ID, "fuzzzy_ink"}) {
    g_autofree gchar* folder = g_build_filename(data_home, name, nullptr);
    if (g_file_test(folder, G_FILE_TEST_IS_DIR)) g_chmod(folder, 0700);
  }
}

int main(int argc, char** argv) {
  keep_data_private();
  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
