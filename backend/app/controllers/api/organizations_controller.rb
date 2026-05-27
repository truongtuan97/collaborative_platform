module Api
  class OrganizationsController < ApiController
    # GET /api/organizations
    def index
      @organizations = current_user.organizations
        .page(@page)
        .per(@per_page)
        .order(created_at: :desc)

      json_response({
        organizations: ActiveModelSerializers::SerializableResource.new(
          @organizations,
          each_serializer: OrganizationSerializer
        ),
        pagination: {
          page: @page,
          per_page: @per_page,
          total: current_user.organizations.count
        }
      })
    end

    # POST /api/organizations
    def create
      @organization = current_user.organizations.build(organization_params)
      @organization.owner = current_user

      if @organization.save
        OrganizationMember.create!(
          organization: @organization,
          user: current_user,
          role: owner
        )
        json_response(OrganizationSerializer.new(@organization), 201)
      else
        error_response(@organization.errors.full_messages.join(", "), 422)
      end
    end

    # GET /api/organizations/:id
    def show
      @organization = Organization.find(params[:id])
      authoriza_organization_access!(@organization)
      json_response(OrganizationSerializer.new(@organization))
    end

    # PATCH /api/organizations/:id
    def update
      @organization = Organization.find(params[:id])
      authorize_organization_admin!(@organization)

      if @organization.update(organization_params)
        json_response(OrganizationSerializer.new(@organization))
      else
        error_response(@organization.errors.full_messages.join(", "), 422)
      end
    end

    # DELETE /api/organizations/:id
    def destroy
      @organization = Organization.find(params[:id])
      authorize_organization_owner!(@organization)
      @organization.destroy
      head :no_content
    end

    private

    def organization_params
      params.require(:organization).permit(:name, :description, :logo_url)
    end

    def authorize_organization_access!(organization)
      member = organization.members.find_by(id: current_user.id)
      raise ForbiddenError unless member
    end

    def authorize_organization_admin!(organization)
      member = organization.organization_members.find_by(user: current_user)
      raise ForbiddenError unless member&.owner? || member&.admin?
    end

    def authorize_organization_owner!(organization)
      raise ForbiddenError unless organization.owner == current_user
    end
  end
end
