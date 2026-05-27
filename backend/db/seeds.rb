# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

[ TaskAssignment, ActivityLog, Mention, Comment, Task, Project, WorkspaceMember, Workspace, OrganizationMember, Organization, User ].each(&:delete_all)

# Create users
user1 = User.create!(
  email: 'alice@example.com',
  password: 'password123',
  first_name: 'Alice',
  last_name: 'Johnson'
)

user2 = User.create!(
  email: 'bob@example.com',
  password: 'password123',
  first_name: 'Bob',
  last_name: 'Smith'
)

user3 = User.create!(
  email: 'charlie@example.com',
  password: 'password123',
  first_name: 'Charlie',
  last_name: 'Brown'
)

# Create organization
org = Organization.create!(
  name: 'Acme Corporation',
  slug: 'acme-corp',
  description: 'Demo organization',
  owner: user1
)

OrganizationMember.create!(
  organization: org,
  user: user1,
  role: :owner
)

OrganizationMember.create!(
  organization: org,
  user: user2,
  role: :member
)

# Create workspace
workspace = Workspace.create!(
  organization: org,
  name: 'Product Development',
  slug: 'product-dev',
  owner: user1
)

WorkspaceMember.create!(workspace: workspace, user: user1, role: :owner)
WorkspaceMember.create!(workspace: workspace, user: user2, role: :member)
WorkspaceMember.create!(workspace: workspace, user: user3, role: :guest)

# Create project
project = Project.create!(
  workspace: workspace,
  name: 'Mobile App',
  slug: 'mobile-app',
  owner: user1
)

# Create tasks
5.times do |i|
  task = Task.create!(
    project: project,
    title: "Implement feature #{i+1}",
    description: "Add new functionality to mobile app",
    created_by: user1,
    status: [ :todo, :in_progress, :done ].sample,
    priority: [ :low, :medium, :high, :urgent ].sample,
    due_date: (i + 1).days.from_now
  )

  # Add assignments
  [ user1, user2 ].sample(1).each do |assigned_user|
    TaskAssignment.create!(
      task: task,
      user: assigned_user,
      assigned_by: user1
    )
  end

  # Add comments
  3.times do |j|
    Comment.create!(
      task: task,
      user: [ user1, user2, user3 ].sample,
      content: "This is comment #{j+1} on task #{i+1}"
    )
  end
end

puts "✅ Seeding completed!"
puts "Users created: #{User.count}"
puts "Organizations: #{Organization.count}"
puts "Workspaces: #{Workspace.count}"
puts "Projects: #{Project.count}"
puts "Tasks: #{Task.count}"
puts "Comments: #{Comment.count}"
