#include <emacs-module.h>
#include <gtk/gtk.h>
#include <stdlib.h>

int plugin_is_GPL_compatible;

static GtkCssProvider *global_provider = NULL;

static emacs_value Finject_gtk_css(emacs_env *env, ptrdiff_t nargs,
                                   emacs_value args[], void *data) {
  (void)data;
  if (nargs != 1)
    return env->intern(env, "nil");

  ptrdiff_t size = 0;
  if (!env->copy_string_contents(env, args[0], NULL, &size) || size <= 0)
    return env->intern(env, "nil");

  char *css_string = malloc((size_t)size);
  if (!css_string)
    return env->intern(env, "nil");

  if (!env->copy_string_contents(env, args[0], css_string, &size)) {
    free(css_string);
    return env->intern(env, "nil");
  }

  GdkScreen *screen = gdk_screen_get_default();
  if (!screen) {
    free(css_string);
    return env->intern(env, "nil");
  }

  if (!global_provider) {
    global_provider = gtk_css_provider_new();
    gtk_style_context_add_provider_for_screen(
        screen, GTK_STYLE_PROVIDER(global_provider),
        GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  }

  GError *error = NULL;
  gboolean ok =
      gtk_css_provider_load_from_data(global_provider, css_string, -1, &error);
  free(css_string);

  if (!ok) {
    if (error) {
      emacs_value err_sym = env->intern(env, "error");
      emacs_value msg =
          env->make_string(env, error->message, strlen(error->message));
      env->non_local_exit_signal(env, err_sym, msg);
      g_error_free(error);
    }
    return env->intern(env, "nil");
  }

  return env->intern(env, "t");
}

int emacs_module_init(struct emacs_runtime *ert) {
  emacs_env *env = ert->get_environment(ert);

  emacs_value func = env->make_function(env, 1, 1, Finject_gtk_css,
                                        "Inject GTK CSS dynamically.", NULL);
  emacs_value symbol = env->intern(env, "pgtk-inject-css");
  emacs_value fset = env->intern(env, "fset");
  emacs_value fset_args[] = {symbol, func};
  env->funcall(env, fset, 2, fset_args);

  emacs_value provide = env->intern(env, "provide");
  emacs_value feature = env->intern(env, "pgtkcss");
  env->funcall(env, provide, 1, &feature);

  return 0;
}
