class NotifyMentionedUsersJob < ApplicationJob
  queue_as :default

  def perform(comment_id)
    @comment = Comment.find(comment_id)
    
    @comment.mentions.each do |mention|
      send_mention_notification(mention)
    end
  end

  private

  def send_mention_notification(mention)
    # Send notification
    # In Phase 2 we'll add real-time WebSocket notifications
    Rails.logger.info("Notification sent to #{mention.mentioned_user.email}")
  end
end