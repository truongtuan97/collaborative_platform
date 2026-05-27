require 'rails_helper'

RSpec.describe Api::CommentsController, type: :request do
  let(:user) { create(:user) }
  let(:workspace) { create(:workspace_with_member, owner: user) }
  let(:project) { create(:project, workspace: workspace, owner: user) }
  let(:task) { create(:task, project: project, created_by: user) }
  let(:comment) { create(:comment, task: task, user: user) }
  let(:headers) { user_headers(user) }

  describe 'GET /api/tasks/:task_id/comments' do
    before do
      create_list(:comment, 3, task: task, user: user)
    end

    it 'returns task comments' do
      get "/api/tasks/#{task.id}/comments", headers: headers

      expect(response).to have_http_status(200)
      json = JSON.parse(response.body)
      expect(json['comments'].length).to eq(3)
    end
  end

  describe 'POST /api/tasks/:task_id/comments' do
    it 'creates comment with mentions' do
      other_user = create(:user, email: 'other@example.com')
      workspace.members << other_user

      expect {
        post "/api/tasks/#{task.id}/comments",
          params: {
            comment: {
              content: "Hey @#{other_user.email}, check this out!"
            }
          },
          headers: headers
      }.to change(Comment, :count).by(1)

      expect(response).to have_http_status(201)
      new_comment = Comment.last
      expect(new_comment.mentions.count).to eq(1)
    end
  end

  describe 'PATCH /api/comments/:id' do
    it 'updates comment' do
      patch "/api/comments/#{comment.id}",
        params: {
          comment: { content: 'Updated content' }
        },
        headers: headers

      expect(response).to have_http_status(200)
      expect(comment.reload.content).to eq('Updated content')
    end
  end
end