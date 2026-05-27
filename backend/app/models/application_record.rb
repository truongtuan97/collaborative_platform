class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  # Prevent N+1 queries with default eager loading
  # if Rails.env.development?
  #   default_scope do 
  #     self.name == "User" ? includes(:user) : all
  # end
end