# frozen_string_literal: true
module Jobs
  class AutoViewsInitial < ::Jobs::Base
    def execute(args)
      topic = Topic.find_by(id: args[:topic_id])
      return unless topic
      return unless SiteSetting.auto_suite_enabled
      return unless SiteSetting.auto_suite_enable_auto_views

      new_views = rand(180..850)
      topic.update(views: new_views)
      Rails.logger.info("[AutoSuite] initial views topic #{topic.id} -> #{new_views}")
    rescue => e
      Rails.logger.error("[AutoSuite] initial views failed: #{e.message}")
    end
  end
end
