require 'rails_helper'

RSpec.describe Api::TasksController, type: :request do
  let(:user) { create(:user) }
  let(:workspace) { create(:workspace_with_member, owner: user) }
  let(:project) { create(:project, workspace: workspace, owner: user) }
  let(:headers) { user_headers(user) }

  describe 'GET /api/projects/:project_id/tasks' do
    before do
      create_list(:task, 5, project: project, created_by: user)
    end

    it 'returns paginated tasks' do
      get "/api/projects/#{project.id}/tasks", headers: headers
      expect(response).to have_http_status(200)
      json = JSON.parse(response.body)
      expect(json['tasks'].length).to eq(5)
      expect(json['pagination']['total']).to eq(5)
    end

    it 'filter by status' do
      todo_tasks = Task.where(project: project, status: :todo)
      get "/api/projects/#{project.id}/tasks?status=todo", headers: headers

      expect(response).to have_http_status(200)
      json = JSON.parse(response.body)
      expect(json['tasks'].length).to eq(todo_tasks.count)
    end

    it 'requires authentication' do
      get "/api/projects/#{project.id}/tasks"
      expect(response).to have_http_status(401)
    end
  end

  describe 'POST /api/projects/:project_id/tasks' do
    let(:task_params) do
      {
        task: {
          title: 'New task',
          description: 'Task description',
          priority: :high,
          due_date: 2.days.from_now
        }
      }
    end

    it 'create a new task' do
      expect {
          post "/api/projects/#{project.id}/tasks",
          params: task_params,
          headers: headers
      }.to change(Task, :count).by(1)

      expect(response).to have_http_status(201)
      json = JSON.parse(response.body)
      expect(json['title']).to eq('New task')
    end

    it 'validates required fields' do
      post "/api/projects/#{project.id}/tasks",
        params: { task: { title: '' } },
        headers: headers

      expect(response).to have_http_status(422)
    end
  end

  describe 'PATCH /api/tasks/:id' do
    let!(:task) { create(:task, project: project, created_by: user) }

    it 'updates task with optimistic locking' do
      patch "/api/tasks/#{task.id}",
        params: {
          task: {
            title: 'Updated Title',
            lock_version: task.lock_version
          }
        },
        headers: headers

      expect(response).to have_http_status(200)
      expect(task.reload.title).to eq('Updated Title')
    end

    it 'returns 409 on stale object' do
      patch "/api/tasks/#{task.id}",
        params: {
          task: {
            title: 'Updated Title',
            lock_version: 999  # Wrong version
          }
        },
        headers: headers

      expect(response).to have_http_status(409)
    end
  end

  describe 'DELETE /api/tasks/:id' do
    let!(:task) { create(:task, project: project, created_by: user) }

    it 'deletes task' do
      expect {
        delete "/api/tasks/#{task.id}", headers: headers
      }.to change(Task, :count).by(-1)

      expect(response).to have_http_status(204)
    end
  end
end