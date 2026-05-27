module Api
  class TasksController < ApiController
    # GET /api/projects/:project_id/tasks
    # List tasks with filtering and pagination
    def index
      @project = Project.find(params[:project_id])
      authorize_project_access!(@project)

      @tasks = TasksQuery.new(@project, current_user, filter_params).execute
        .includes(:assignees, :comments, :activity_logs, :created_by)
        .page(@page)
        .per(@per_page)
        .order(created_at: :desc)

      json_response({
        tasks: ActiveModelSerializers::SerializableResource.new(
          @tasks,
          each_serializer: TaskSerializer
        ),
        pagination: pagination_info(@tasks),
        filters: {
          status: params[:status],
          priority: params[:priority],
          assigned_to: params[:assigned_to]
        }
      })
    end

    # POST /api/projects/:project_id/tasks
    # Create task
    def create
      @project = Project.find(params[:project_id])
      authorize_project_access!(@project)

      @task = @project.tasks.build(task_params)
      @task.created_by = current_user

      ActiveRecord::Base.transaction do
        if @task.save
          ActivityLog.create!(
            task: @task,
            action: :created,
            user: current_user,
            details: { title: @task.title }
          )

          render json: @task, serializer: TaskSerializer, status: 201
        else
          error_response(@task.errors.full_messages.join(", "), 422)
        end
      end
    end

    # GET /api/tasks/:id
    def show
      @task = Task.find(params[:id])
      authorize_project_access!(@task.project)
      render json: @task, serializer: TaskSerializer, status: 200
    end

    # PATCH /api/tasks/:id
    # Update with optimistic locking
    def update
      @task = Task.find(params[:id])
      authorize_project_access!(@task.project)

      old_status = @task.status
      old_priority = @task.priority

      begin
        @task.update!(task_update_params)

        # Log changes
        log_task_changes(@task, old_status, old_priority)

        render json: @task, serializer: TaskSerializer, status: 200
      rescue ActiveRecord::StaleObjectError
        error_response(
          "This task was modified by another user. Please refresh and try again.",
          409
        )
      rescue ActiveRecord::RecordInvalid => e
        error_response(e.record.errors.full_messages.join(", "), 422)
      end
    end

    # DELETE /api/tasks/:id
    def destroy
      @task = Task.find(params[:id])
      authorize_project_access!(@task.project)

      ActiveRecord::Base.transaction do
        @task.destroy!
      end

      head :no_content
    end

    private

    def task_params
      params.require(:task).permit(:title, :description, :status, :priority, :due_date)
    end

    def task_update_params
      params.require(:task).permit(:title, :description, :status, :priority, :due_date, :lock_version)
    end

    def filter_params
      params.slice(:status, :priority, :assigned_to, :search)
    end

    def authorize_project_access!(project)
      member = project.workspace.members.find_by(id: current_user.id)

      raise ForbiddenError unless member
    end

    def log_task_changes(task, old_status, old_priority)
      changes = {}
      changes[:status] = "#{old_status} → #{task.status}" if old_status != task.status
      changes[:priority] = "#{old_priority} → #{task.priority}" if old_priority != task.priority

      return if changes.empty?

      ActivityLog.create!(
        task: task,
        action: :updated,
        user: current_user,
        details: changes
      )
    end

    def pagination_info(collection)
      {
        page: @page,
        per_page: @per_page,
        total: collection.total_count
      }
    end
  end
end
