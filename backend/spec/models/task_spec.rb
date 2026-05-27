require 'rails_helper'

RSpec.describe Task, type: :model do
  let(:task) { create(:task) }

  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_length_of(:title).is_at_least(3) }
  end

  describe 'associations' do
    it { should belong_to(:project) }
    it { should belong_to(:created_by).class_name('User') }
    it { should have_many(:task_assignments) }
    it { should have_many(:assignees) }
    it { should have_many(:comments) }
  end

  describe 'enums' do
    it { should define_enum_for(:status) }
    it { should define_enum_for(:priority) }
  end

  describe 'scopes' do
    let(:project) { create(:project) }

    before do
      create(:task, project: project, status: :todo)
      create(:task, project: project, status: :in_progress)
      create(:task, project: project, status: :done)
    end

    it '.by_status filters correctly' do
      expect(Task.by_status(:todo).count).to eq(1)
    end

    it '.due_soon returns tasks due in 7 days' do
      create(:task, project: project, due_date: 3.days.from_now)
      create(:task, project: project, due_date: 10.days.from_now)

      expect(Task.due_soon.count).to eq(1)
    end
  end

  describe '#update_with_lock' do
    it 'updates task successfully' do
      result = task.update_with_lock(title: 'New Title')
      expect(result).to be true
      expect(task.title).to eq('New Title')
    end

    it 'handles stale object error' do
      stale_task = Task.find(task.id)
      task.update!(title: 'Updated by someone else')
      result = stale_task.update_with_lock(title: 'New Title')
      expect(result).to be false
    end
  end
end
