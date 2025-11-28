# frozen_string_literal: true
module Jobs
  class AutoReplyJob < ::Jobs::Base
    def execute(args)
      topic = Topic.find_by(id: args[:topic_id])
      return unless topic
      return unless SiteSetting.auto_suite_enabled
      return unless SiteSetting.auto_suite_enable_auto_reply

      usernames = %w[
        niubi12311 niubi12312 niubi12313 niubi12314 niubi12315
        niubi12316 niubi12317 niubi12318 niubi12319 niubi12320
        niubi12321 niubi12322 niubi12323 niubi12324 niubi12325
        awsl zqsg bhys plmm yyds bdjw u1s1 nsdd srds xswl
        neijuan tangping bailan gxfc888 lz168 6767
      ]

      users = User.where(username: usernames)
      return if users.empty?

      min_replies = SiteSetting.auto_suite_reply_min
      max_replies = SiteSetting.auto_suite_reply_max
      reply_count = rand(min_replies..max_replies)

      selected_users = users.sample(reply_count)

      reply_contents = [
        "太棒了！期待更新～",
        "感谢分享，受教了！",
        "这个话题很有意思👍",
        "我也遇到过类似问题～",
        "支持一下！",
        "写得真好！继续加油！",
        "不错的观点，我赞同！",
        "收藏了，有空再看！",
        "讲解很清晰，感谢作者！",
        "这贴质量很高！",
        "长见识了！",
        "感谢分享资源🙏",
        "楼主辛苦了！感谢感谢",
        "感恩分享，好人一生平安！",
        "内容很详细，受益匪浅！",
        "感谢楼上的分享资源！",
        "楼主牛，感谢提供！",
        "楼主太有才了～厉害了",
        "神贴预定！神贴预定！",
        "一不小心又涨姿势了。",
        "沙发！沙发！沙发！",
        "我来了，又来混个脸熟～",
        "哈哈 我只是来看评论的。",
        "论坛越来越热闹了～有意思",
        "论坛有点意思啊 哈哈！",
        "前排打卡！前排打卡！",
        "签到支持！签到支持！",
        "今天也要学习一下！",
        "楼上的能私信我一下不？",
        "有人一起研究吗？有人吗",
        "好久没来了，冒个泡！",
        "继续潜水中～继续潜水中～",
        "置顶不谢！置顶不谢！",
        "留名支持！留名支持！",
        "非常感谢，收藏！感谢感谢",
        "多谢楼主科普！多谢楼主科普！",
        "干货满满，收藏！",
        "写得真详细！",
        "顶 顶 顶顶 顶 顶顶 顶 顶顶 顶 顶",
        "支持下吧，支持下吧",
        "老大我今天第一个报道。老大可以给个版主权限吗",
        "来报道了，来报道了",
        "这是我找到最好的论坛",
        "感谢版主。感谢版主。感谢版主。",
        "现在这种牛逼社区好少了",
        "什么时候建立个交流群吧",
        "支持老哥，支持论坛",
        "论坛有美女吗，论坛有人吗。",
        "这个好全面的社区。不错支持下吧。",
        "这里有没有卖百家乐挂机软件的",
        "有没有更刺激的，更给力的。",
        "求真实，天天刷论坛",
        "社区环境干净，广告少，支持支持",
        "干货很有价值，支持下吧。",
        "牛逼的。牛逼的。牛逼的",
        "支持一下！支持一下！",
        "顶起来！顶起来！顶起来！",
        "学到了，谢谢楼主！",
        "好帖～好帖～好帖，收藏了！",
        "不错不错～不错不错～不错不错～",
        "路过帮顶！路过帮顶！",
        "感觉有用，试试看。",
        "来打个卡～来打个卡～",
        "感谢楼主无私分享！",
        "太及时了，正好用得上！",
        "老铁666！前排占座！",
        "沙发我的！别抢！🛋️😂",
        "俺的天！这操作太猛了！！",
        "直接看傻眼！老铁牛逼！",
        "这波把我家狗都惊呆了！",
        "前排！别抢我沙发！",
        "救命！这也太绝了吧！",
        "前排占位！别挤我！",
        "前排围观！楼主快更！",
        "哥们儿这波操作绝了！",
        "沙发已抢！坐等更新！",
        "这帖必火！已顶上首页！",
        "楼主牛逼！直接封神！",
        "高赞预定！已点赞！",
        "沙发？老子直接睡地板！",
        "前排插队！警察不管！",
        "沙发？不存在，我坐云端！☁️",
        "前排打call！楼主出道！",
        "前排卖艺！打赏瓜子！",
        "沙发我的！楼主别鸽！",
        "前排占坑！楼主快填！",
        "沙发预热！楼主上菜！",
        "前排吃瓜！楼主别藏！",
        "沙发封神！楼主加冕！",
        "前排吃瓜！瓜呢？！",
        "前排打卡！前排打卡！"
      ].shuffle.first(reply_count)

      base_min = SiteSetting.auto_suite_reply_delay_min
      base_max = SiteSetting.auto_suite_reply_delay_max

      selected_users.each_with_index do |user, idx|
        delay = base_min + rand(base_max - base_min + 1) + idx
        Jobs.enqueue_in(
          delay.seconds,
          :create_post_auto_reply,
          topic_id: topic.id,
          user_id: user.id,
          content: reply_contents[idx]
        )
      end
    end
  end
end
