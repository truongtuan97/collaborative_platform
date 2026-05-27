module Api
  class AssignmentsController < ApiController
    # POST /api/tasks/:task_id/assignments
    def create
      @task = Task.find(params[:task_id])
      authorize_project_access!(@task.project)

      @user = User.find(params[:user_id])

      @assignment = @task.task_assignments.build(
        user: @user,
        assigned_by: current_user
      )

      if @assignment.save
        json_response(AssignmentSerializer.new(@assignment), 201)
      else
        error_response(@assignment.errors.full_messages.join(", "), 422)
      end
    end

    # DELETE /api/tasks/:task_id/assignments/:id
    def destroy
      @task = Task.find(params[:task_id])
      authorize_project_access!(@task.project)

      @assignment = TaskAssignment.find(params[:id])
      @assignment.destroy
      head :no_content
    end

    private

    def authorize_project_access!(project)
      member = project.workspace.members.find_by(id: current_user.id)
      raise ForbiddenError unless member
    end
  end
end
