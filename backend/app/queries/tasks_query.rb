class TasksQuery
  def initialize(project, user, filters = {})
    @project = project
    @user = user
    @filters = filters
  end

  def execute
    relation = @project.tasks

    # Filter by status
    relation = relation.by_status(@filters[:status]) if @filters[:status].present?

    # Filter by priority
    relation = relation.by_priority(@filters[:priority]) if @filters[:priority].present?

    # Filter by assignee
    if @filters[:assigned_to].present?
      relation = relation.joins(:assignees)
        .where(users: { id: @filters[:assigned_to] })
        .distinct
    end

    # Full-text search
    if @filters[:search].present?
      relation = relation.where("title ILIKE ? OR description ILIKE ?",
        "%#{@filters[:search]}%", "%#{@filters[:search]}%")
    end

    relation
  end
end
