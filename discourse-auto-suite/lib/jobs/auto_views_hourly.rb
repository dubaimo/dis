# frozen_string_literal: true
module Jobs
  class AutoViewsHourly < ::Jobs::Scheduled
    every 1.hour

    def execute(args)
      return unless SiteSetting.auto_suite_enabled
      return unless SiteSetting.auto_suite_enable_auto_views

      max_views = SiteSetting.auto_suite_hourly_max_views
      min_inc   = SiteSetting.auto_suite_hourly_min_inc
      max_inc   = SiteSetting.auto_suite_hourly_max_inc

      Topic.where('views < ?', max_views).find_each do |topic|
        inc = rand(min_inc..max_inc)
        topic.increment!(:views, inc)
        Rails.logger.info("[AutoSuite] hourly +#{inc} views for topic #{topic.id}")
      end
    rescue => e
      Rails.logger.error("[AutoSuite] hourly job failed: #{e.message}")
    end
  end
end
