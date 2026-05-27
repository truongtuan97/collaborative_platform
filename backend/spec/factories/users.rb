FactoryBot.define do
  factory :user do
    email { Faker::Internet.email }
    password { "password123" }
    password_confirmation { "password123" }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    status { :active }
  end

  factory :organization do
    name { Faker::Company.name }
    slug { name.downcase.gsub(/[^\w\s-]/, '').gsub(/\s+/, '-') }
    owner { association :user }
  end

  factory :workspace do
    organization { association :organization }
    name { Faker::Lorem.unique.words(number: 2).join(' ') }
    slug { name.downcase.gsub(/[^\w\s-]/, '').gsub(/\s+/, '-') }
    owner { association :user }

    factory :workspace_with_member do
      after(:create) do |workspace, _evaluator|
        create(:workspace_member, workspace: workspace, user: workspace.owner)
      end
    end
  end

  factory :workspace_member do
    workspace
    user
    role { :member }
  end

  factory :project do
    workspace { association :workspace }
    name { Faker::Lorem.sentence }
    slug { name.downcase.gsub(/[^\w\s-]/, '').gsub(/\s+/, '-') }
    owner { association :user }
  end

  factory :task do
    project { association :project }
    title { Faker::Lorem.sentence }
    created_by { association :user }
    status { :todo }
    priority { :medium }
  end

  factory :comment do
    task { association :task }
    content { 'test' }
  end
end
