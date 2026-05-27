module Api
  class WorkspacesController < ApiController
    # GET /api/organizations/:organization_id/workspaces
    def index
      @organization = Organization.find(params[:organization_id])
      authorize_organization_access!(@organization)

      @workspaces = @organization.workspaces
        .page(@page)
        .per(@per_page)
        .order(created_at: :desc)

      json_response({
        workspaces: ActiveModelSerializers::SerializableResource.new(
          @workspaces,
          each_serializer: WorkspaceSerializer
        ),
        pagination: pagination_info(@workspaces)
      })
    end

    # POST /api/organizations/:organization_id/workspaces
    def create
      @organization = Organization.find(params[:organization_id])
      authorize_organization_access!(@organization)

      @workspace = @organization.workspaces.build(workspace_params)
      @workspace.owner = current_user

      if @workspace.save
        WorkspaceMember.create!(
          workspace: @workspace,
          user: current_user,
          role: :owner
        )
        json_response(WorkspaceSerializer.new(@workspace), 201)
      else
        error_response(@workspace.errors.full_messages.join(', '), 422)
      end
    end

    # GET /api/workspaces/:id
    def show
      @workspace = Workspace.find(params[:id])
      authorize_workspace_access!(@workspace)
      json_response(WorkspaceSerializer.new(@workspace))
    end

    # PATCH /api/workspaces/:id
    def update
      @workspace = Workspace.find(params[:id])
      authorize_workspace_admin!(@workspace)

      if @workspace.update(workspace_params)
        json_response(WorkspaceSerializer.new(@workspace))
      else
        error_response(@workspace.errors.full_messages.join(', '), 422)
      end
    end

    # DELETE /api/workspaces/:id
    def destroy
      @workspace = Workspace.find(params[:id])
      authorize_workspace_owner!(@workspace)
      @workspace.destroy
      head :no_content
    end

    private

    def workspace_params
      params.require(:workspace).permit(:name, :description, :avatar_url)
    end

    def authorize_organization_access!(organization)
      member = organization.members.find_by(id: current_user.id)
      raise ForbiddenError unless member
    end

    def authorize_workspace_access!(workspace)
      member = workspace.members.find_by(id: current_user.id)
      raise ForbiddenError unless member
    end

    def authorize_workspace_admin!(workspace)
      member = workspace.workspace_members.find_by(user: current_user)
      raise ForbiddenError unless member&.owner? || member&.admin?
    end

    def authorize_workspace_owner!(workspace)
      raise ForbiddenError unless workspace.owner == current_user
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