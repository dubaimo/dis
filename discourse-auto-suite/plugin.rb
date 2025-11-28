# frozen_string_literal: true
# name: discourse-auto-suite
# about: Auto reply, auto views, auto-activate users - All in One
# version: 1.0
# authors: Jun Liu

enabled_site_setting :auto_suite_enabled

after_initialize do
  module ::DiscourseAutoSuite
    PLUGIN_NAME ||= "discourse-auto-suite"
  end

  # 1) Auto-activate users (no email confirmation)
  DiscourseEvent.on(:user_created) do |user|
    begin
      user.email_confirmed = true if user.respond_to?(:email_confirmed)
      user.active          = true if user.respond_to?(:active)
      user.approved        = true if user.respond_to?(:approved)
      user.approved_by_id  ||= -1 if user.respond_to?(:approved_by_id)
      user.save!(validate: false)
    rescue => e
      Rails.logger.error("[AutoSuite] user activate failed: #{e.message}")
    end
  end

  if defined?(UserEmail)
    UserEmail.class_eval do
      def confirmable?
        false
      end
    end
  end

  # 2) Auto reply
  require_dependency "post_creator"
  require_relative "lib/jobs/auto_reply_job"
  require_relative "lib/jobs/create_post_auto_reply"

  DiscourseEvent.on(:topic_created) do |topic|
    next unless SiteSetting.auto_suite_enabled
    next unless SiteSetting.auto_suite_enable_auto_reply

    Jobs.enqueue_in(
      SiteSetting.auto_suite_first_delay.seconds,
      :auto_reply_job,
      topic_id: topic.id
    )
  end

  # 3) Auto views
  require_relative "lib/jobs/auto_views_initial"
  require_relative "lib/jobs/auto_views_add"
  require_relative "lib/jobs/auto_views_hourly"

  DiscourseEvent.on(:topic_created) do |topic|
    next unless SiteSetting.auto_suite_enabled
    next unless SiteSetting.auto_suite_enable_auto_views

    Jobs.enqueue_in(
      SiteSetting.auto_suite_views_initial_delay.seconds,
      :auto_views_initial,
      topic_id: topic.id
    )
  end

  DiscourseEvent.on(:post_created) do |post|
    next unless SiteSetting.auto_suite_enabled
    next unless SiteSetting.auto_suite_enable_auto_views

    Jobs.enqueue(
      :auto_views_add,
      topic_id: post.topic.id
    )
  end
end
