# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     Demo.Repo.insert!(%Demo.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias Demo.Repo
alias Demo.Accounts.User
alias Demo.Management.Menu

parent = Repo.insert! %Menu{
  parent_id: nil,
  title: "Management",
  icon: nil,
  uri: nil,
  order: 0
}

Repo.insert! %Menu{
  parent_id: parent.id,
  title: "User Management",
  icon: nil,
  uri: "/system/user",
  order: 0
}

Repo.insert! %Menu{
  parent_id: parent.id,
  title: "Role Management",
  icon: nil,
  uri: "/system/role",
  order: 0
}

Repo.insert! %Menu{
  parent_id: parent.id,
  title: "Permission Management",
  icon: nil,
  uri: "/system/permission",
  order: 0
}

Repo.insert! %Menu{
  parent_id: parent.id,
  title: "Menu Management",
  icon: nil,
  uri: "/system/menu",
  order: 0
}

Repo.insert! %Menu{
  parent_id: parent.id,
  title: "Operation Logs",
  icon: nil,
  uri: "/system/logs",
  order: 0
}

Repo.insert! %User{
  name: "admin",
  email: "admin@test.com",
  hashed_password: "$2b$12$1DAJnmRwsPp8W7iwK8GkmOlmtkmtn7yIRt.yKZ6Yd5f0RA195HnnK"
}
