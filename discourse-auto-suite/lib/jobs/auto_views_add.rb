# frozen_string_literal: true
module Jobs
  class AutoViewsAdd < ::Jobs::Base
    def execute(args)
      topic = Topic.find_by(id: args[:topic_id])
      return unless topic
      return unless SiteSetting.auto_suite_enabled
      return unless SiteSetting.auto_suite_enable_auto_views

      inc = rand(1..5)
      topic.increment!(:views, inc)
      Rails.logger.info("[AutoSuite] reply add views topic #{topic.id} +#{inc}")
    rescue => e
      Rails.logger.error("[AutoSuite] reply add views failed: #{e.message}")
    end
  end
end
