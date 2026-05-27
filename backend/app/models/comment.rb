class Comment < ApplicationRecord
  belongs_to :task, counter_cache: true
  belongs_to :user
  has_many :mentions, dependent: :destroy

  validates :content, presence: true, length: { minimum: 1, maximum: 5000 }

  after_create :process_mentions

  scope :ordered, -> { order(created_at: :asc) }

  after_create_commit { CachingService.invalidate_task(task) }

  def process_mentions
    # Tìm @mentions trong content
    mentioned_emails = content.scan(/@([\w\-\.]+@[\w\-\.]+)/).flatten
    User.where(email: mentioned_emails).each do |mentioned_user|
      Mention.create!(comment: self, mentioned_user: mentioned_user)
    end
  end
end
