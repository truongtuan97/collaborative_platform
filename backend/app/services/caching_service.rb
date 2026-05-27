class CachingService
  CACHE_EXPIRY = 1.hour

  class << self
    def cache_user(user)
      Rails.cache.write(
        "user:#{user.id}",
        user,
        expires_in: CACHE_EXPIRY
      )
    end

    def get_user(id)
      Rails.cache.fetch("user:#{id}", expires_in: CACHE_EXPIRY) do
        User.find(id)
      end
    end

    def cache_workspace_projects(workspace)
      Rails.cache.write(
        "workspace:#{workspace.id}:projects",
        workspace.projects,
        expires_in: CACHE_EXPIRY
      )
    end

    def invalidate_task(task)
      Rails.cache.delete("task:#{task.id}")
      Rails.cache.delete("project:#{task.project_id}:tasks")
    end

    def clear_workspace_cache(workspace)
      Rails.cache.delete("workspace:#{workspace.id}:projects")
    end
  end
end
