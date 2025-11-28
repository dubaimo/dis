# frozen_string_literal: true
module Jobs
  class CreatePostAutoReply < ::Jobs::Base
    def execute(args)
      user  = User.find_by(id: args[:user_id])
      topic = Topic.find_by(id: args[:topic_id])
      return unless user && topic
      return if topic.closed? || topic.archived?

      PostCreator.create!(
        user,
        topic_id: topic.id,
        raw: args[:content],
        skip_validations: true
      )
    end
  end
end
