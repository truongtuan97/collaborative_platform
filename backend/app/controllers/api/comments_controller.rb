module Api
  class CommentsController < ApiController
    # GET /api/tasks/:task_id/comments
    def index
      @task = Task.find(params[:task_id])
      authorize_project_access!(@task.project)

      @comments = @task.comments
        .includes(:user, :mentions)
        .ordered
        .page(@page)
        .per(@per_page)

      json_response({
        comments: ActiveModelSerializers::SerializableResource.new(
          @comments,
          each_serializer: CommentSerializer
        ),
        pagination: pagination_info(@comments)
      })
    end

    # POST /api/tasks/:task_id/comments
    def create
      @task = Task.find(params[:task_id])
      authorize_project_access!(@task.project)

      @comment = @task.comments.build(comment_params)
      @comment.user = current_user

      ActiveRecord::Base.transaction do
        if @comment.save
          ActivityLog.create!(
            task: @task,
            action: :commented,
            user: current_user,
            details: { comment_id: @comment.id }
          )

          render json: @comment, serializer: CommentSerializer, status: 201
        else
          error_response(@comment.errors.full_messages.join(", "), 422)
        end
      end
    end

    # PATCH /api/comments/:id
    def update
      @comment = Comment.find(params[:id])
      authorize_comment_access!(@comment)

      if @comment.update(comment_params)
        render json: @comment, serializer: CommentSerializer, status: 200
      else
        error_response(@comment.errors.full_messages.join(", "), 422)
      end
    end

    # DELETE /api/comments/:id
    def destroy
      @comment = Comment.find(params[:id])
      authorize_comment_access!(@comment)
      @comment.destroy
      head :no_content
    end

    private

    def comment_params
      params.require(:comment).permit(:content)
    end

    def authorize_project_access!(project)
      member = project.workspace.members.find_by(id: current_user.id)
      raise ForbiddenError unless member
    end

    def authorize_comment_access!(comment)
      raise ForbiddenError unless comment.user == current_user ||
                                  comment.task.created_by == current_user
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
