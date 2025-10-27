defmodule DemoWeb.Router do
  use DemoWeb, :router

  import DemoWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DemoWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
    plug DemoWeb.Plugs.OperationLogger
  end

  ## Authentication routes

  scope "/", DemoWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{DemoWeb.UserAuth, :require_authenticated}] do
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email

      live "/system/user", SystemLive.User, :list
      live "/system/role", SystemLive.Role, :list
      live "/system/menu", SystemLive.Menu, :list
      live "/system/permission", SystemLive.Permission, :list
      live "/system/logs", SystemLive.Logs, :list
    end

    post "/system/user", UserController, :create_user
    post "/system/user/export/:id", UserController, :export_user
    put "/system/user", UserController, :update_user
    delete "/system/user/:id", UserController, :delete

    post "/system/role", RoleController, :create_role
    post "/system/role/export/:id", RoleController, :export_role
    put "/system/role", RoleController, :update_role
    delete "/system/role/:id", RoleController, :delete

    post "/system/permission", PermissionController, :create_permission
    post "/system/permission/export/:id", PermissionController, :export_permission
    put "/system/permission", PermissionController, :update_permission
    delete "/system/permission/:id", PermissionController, :delete

    post "/system/menu", MenuController, :create_menu
    put "/system/menu", MenuController, :update_menu
    delete "/system/menu/:id", MenuController, :delete

    post "/system/logs/export/:id", LogController, :export_log
    delete "/system/logs/:id", LogController, :delete

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", DemoWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{DemoWeb.UserAuth, :mount_current_scope}] do
      live "/", UserLive.Login, :new
      live "/users/log-in", UserLive.Login, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end

end
