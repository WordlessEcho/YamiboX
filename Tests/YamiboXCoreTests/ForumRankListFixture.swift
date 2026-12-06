import Foundation
@testable import YamiboXCore

enum ForumRankListFixture {
    static let notice = "排行榜数据已被缓存，上次于 2026-12-6 18:38 被更新，下次将于 2026-12-6 23:38 进行更新"
    static let nonRankListPage = "<html><body><p>hi</p></body></html>"

    static let firstPollAvatarPath = "uc_server/data/avatar/000/00/10/03_avatar_middle.jpg"
    static let secondPollAvatarPath = "uc_server/data/avatar/000/00/10/04_avatar_middle.jpg"
    static let firstMemberAvatarPath = "uc_server/data/avatar/000/00/20/01_avatar_middle.jpg"
    static let secondMemberAvatarPath = "uc_server/data/avatar/000/00/20/02_avatar_middle.jpg"
    static let thirdMemberAvatarPath = "uc_server/data/avatar/000/00/20/03_avatar_middle.jpg"

    static func siteURLString(_ path: String) -> String {
        YamiboDomain.url(forSitePath: path)!.absoluteString
    }

    static func thread(includingUnsupportedTypes: Bool = false) -> String {
        threadPage(rows: [
            threadRow(rank: 1, tid: "900101", title: "示例主题一", uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53"),
            threadRow(rank: 2, tid: "900102", title: "示例主题二", uid: "1002", author: "测试用户乙", date: "2026-12-4 21:06"),
            threadRow(rank: 3, tid: "900103", title: "示例主题三", uid: "1002", author: "测试用户乙", date: "2026-12-5 21:00"),
            threadRow(rank: 4, tid: "900104", title: "示例主题四 &amp; 附录", uid: "1003", author: "测试用户丙", date: "2026-12-3 21:04")
        ], includingUnsupportedTypes: includingUnsupportedTypes)
    }

    static func threadWithDuplicateRows() -> String {
        threadPage(rows: [
            threadRow(rank: 1, tid: "900101", title: "示例主题一", uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53"),
            threadRow(rank: 2, tid: "900101", title: "示例主题一（重复）", uid: "1001", author: "测试用户甲", date: "2026-11-30 17:53"),
            threadRow(rank: 3, tid: "900102", title: "示例主题二", uid: "1002", author: "测试用户乙", date: "2026-12-4 21:06")
        ], includingUnsupportedTypes: false)
    }

    static func poll() -> String {
        let items = [
            pollItem(rank: 1, tid: "900201", title: "示例投票一", uid: "1003", author: "测试用户丙",
                     avatar: siteURLString(firstPollAvatarPath), joins: 680, heat: 599, date: "2026-12-4 21:06"),
            pollItem(rank: 2, tid: "900202", title: "示例投票二", uid: "1004", author: "测试用户丁",
                     avatar: siteURLString(secondPollAvatarPath), joins: 671, heat: 512, date: "2026-12-3 20:15"),
            pollItem(rank: 3, tid: "900203", title: "示例投票三", uid: "1003", author: "测试用户丙",
                     avatar: siteURLString(firstPollAvatarPath), joins: 45, heat: 88, date: "2026-12-1 09:30")
        ]
        return page(title: "投票热度排行", heading: "投票排行", selectedType: .poll, navigation: """
        <div class="dhnv flex-box cl" style="border-top: 0;">
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=heats&amp;orderby=thisweek&amp;mobile=2" class="flex mon">热度排行</a>
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=favtimes&amp;orderby=thisweek&amp;mobile=2" class="flex">收藏排行</a>
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=sharetimes&amp;orderby=thisweek&amp;mobile=2" class="flex">分享排行</a>
        </div>
        """, content: """
        <div id="ct" class="bodybox p10 cl" style="padding-top: 0 !important;">
        <p id="before" class="tbmu">
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=heats&amp;orderby=thisweek&amp;mobile=2" id="604800" class="a" />本周</a><span class="pipe">|</span>
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=heats&amp;orderby=thismonth&amp;mobile=2" id="2592000"  />本月</a><span class="pipe">|</span>
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=heats&amp;orderby=today&amp;mobile=2" id="86400"  />今日</a><span class="pipe">|</span>
        <a href="misc.php?mod=ranklist&amp;type=poll&amp;view=heats&amp;orderby=all&amp;mobile=2" id="all"  />全部</a>
        </p>
        <ul class="el pll">\(items.joined(separator: "\n"))
        </ul>
        <div class="pgs cl mt10"></div>
        <div class="notice">\(notice)</div>
        </div>
        """)
    }

    static func activityWithoutEntries() -> String {
        page(title: "活动热度排行", heading: "活动排行", selectedType: .activity, navigation: """
        <div class="dhnv flex-box cl" style="border-top: 0;">
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=heats&amp;orderby=thismonth&amp;mobile=2" class="flex mon">热度排行</a>
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=favtimes&amp;orderby=thismonth&amp;mobile=2" class="flex">收藏排行</a>
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=sharetimes&amp;orderby=thismonth&amp;mobile=2" class="flex">分享排行</a>
        </div>
        """, content: """
        <div id="ct" class="bodybox p10 cl" style="padding-top: 0 !important;">
        <p id="before" class="tbmu">
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=heats&amp;orderby=thismonth&amp;mobile=2" id="2592000" class="a" />本月</a><span class="pipe">|</span>
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=heats&amp;orderby=thisweek&amp;mobile=2" id="604800"  />本周</a><span class="pipe">|</span>
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=heats&amp;orderby=today&amp;mobile=2" id="86400"  />今日</a><span class="pipe">|</span>
        <a href="misc.php?mod=ranklist&amp;type=activity&amp;view=heats&amp;orderby=all&amp;mobile=2" id="all"  />全部</a>
        </p>
        <div class="emp">没有相关数据</div>
        <div class="notice">\(notice)</div>
        </div>
        """)
    }

    static func forum() -> String {
        let rows = [
            boardRow(rank: 1, fid: "9001", name: "示例版块甲", count: 73672),
            boardRow(rank: 2, fid: "9002", name: "示例版块乙", count: 55744),
            boardRow(rank: 3, fid: "9003", name: "示例版块丙", count: 32317)
        ]
        return page(title: "版块发帖排行", heading: "版块排行", selectedType: .forum, navigation: secondaryTabs("""
        <li class="swiper-slide mon"><a href="misc.php?mod=ranklist&amp;type=forum&amp;view=threads&amp;mobile=2">发帖排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=forum&amp;view=posts&amp;mobile=2">回复排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=forum&amp;view=today&amp;mobile=2">最近 24 小时发帖排行</a></li>
        """), content: """
        <div id="ct" class="bodybox p10 cl" style="padding-top: 0 !important;">
        <div class="tl">
        <table cellspacing="0" cellpadding="0">
        <tr>
        <td class="icn" height="36">&nbsp;</td>
        <th>版块</th>
        <td width="100">
        发帖</td>
        </tr>\(rows.joined(separator: "\n"))
        </table>
        </div>
        <div class="notice">\(notice)</div>
        </div>
        """)
    }

    static func member() -> String {
        let items = [
            memberItem(rank: 1, uid: "2001", name: "示例会员甲", color: "#9932cc", avatar: firstMemberAvatarPath,
                       group: "粮仓组", stats: "积分数: 204159人气: 62133"),
            memberItem(rank: 2, uid: "2002", name: "示例会员乙", color: "#0033ff", avatar: secondMemberAvatarPath,
                       group: "版主", stats: "积分数: 61935人气: 54351"),
            memberItem(rank: 3, uid: "2003", name: "示例会员丙", color: "#333333", avatar: thirdMemberAvatarPath,
                       group: nil, stats: "积分数: 35791人气: 52030")
        ]
        return page(title: "积分排行", heading: "用户排行", selectedType: .member, navigation: secondaryTabs("""
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=beauty&amp;mobile=2">美女排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=handsome&amp;mobile=2">帅哥排行</a></li>
        <li class="swiper-slide mon"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=credit&amp;mobile=2">积分排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=friendnum&amp;mobile=2">好友数排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=invite&amp;mobile=2">邀请排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=post&amp;mobile=2">发帖数排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=blog&amp;mobile=2">日志数排行</a></li>
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;type=member&amp;view=onlinetime&amp;mobile=2">在线时间排行</a></li>
        """), content: """
        <div id="ct" class="bodybox p10 cl">
        <script type="text/javascript">
        function checkCredit(id) {
        var idval = parseInt(getID(id).value);
        if(idval < 1) {
        showDialog('您所填写的不能小于1', 'notice', '提示信息', null, 0);
        return false;
        }
        return true;
        }
        </script>
        <div class="xld xlda hasrank">\(items.joined(separator: "\n"))
        </div>
        <div class="notice">\(notice)</div></div>
        """)
    }

    private static func threadPage(rows: [String], includingUnsupportedTypes: Bool) -> String {
        page(
            title: "帖子回复排行",
            heading: "帖子排行",
            selectedType: .thread,
            includingUnsupportedTypes: includingUnsupportedTypes,
            navigation: """
            <div class="dhnv flex-box cl" style="border-top: 0;">
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=replies&amp;orderby=thisweek&amp;mobile=2" class="flex mon">回复排行</a>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=views&amp;orderby=thisweek&amp;mobile=2" class="flex">查看排行</a>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=sharetimes&amp;orderby=thisweek&amp;mobile=2" class="flex">分享排行</a>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=favtimes&amp;orderby=thisweek&amp;mobile=2" class="flex">收藏排行</a>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=heats&amp;orderby=thisweek&amp;mobile=2" class="flex">热度排行</a>
            </div>
            """,
            content: """
            <div id="ct" class="bodybox p10 cl" style="padding-top: 0 !important;">
            <p id="before" class="tbmu bw0">
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=replies&amp;orderby=thisweek&amp;mobile=2" id="604800" class="a" />本周</a><span class="pipe">|</span>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=replies&amp;orderby=thismonth&amp;mobile=2" id="2592000"  />本月</a><span class="pipe">|</span>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=replies&amp;orderby=today&amp;mobile=2" id="86400"  />今日</a><span class="pipe">|</span>
            <a href="misc.php?mod=ranklist&amp;type=thread&amp;view=replies&amp;orderby=all&amp;mobile=2" id="all"  />全部</a>
            </p>
            <div class="tl">
            <table cellspacing="0" cellpadding="0">
            <tbody>
            <tr class="th">
            <td class="icn">&nbsp;</td>
            <th>主题</th>
            <td class="by">作者</td>
            </tr>
            </tbody>\(rows.joined(separator: "\n"))
            </table>
            </div>
            <div class="notice">\(notice)</div>
            </div>
            """
        )
    }

    private static func page(
        title: String,
        heading: String,
        selectedType: ForumRankListType,
        includingUnsupportedTypes: Bool = false,
        navigation: String,
        content: String
    ) -> String {
        """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=no, minimum-scale=1.0, maximum-scale=1.0">
        <title>\(title) - 排行榜 -  示例论坛 -  手机版 - Powered by Discuz!</title>
        </head>
        <body id="misc" class="pg_ranklist">
        <div id="header-padding"></div>
        <div id="append_parent"></div><div class="header cl">
        <div class="mz"><a href="javascript:history.back();"><i class="dm-c-left"></i></a></div>
        <h2>\(heading)</h2>
        <div class="my"><a href="index.php?mobile=2"><i class="dm-house"></i></a></div>
        </div><div class="dhnav_box">
        <div id="dhnav">
        <div id="dhnav_li">
        <ul class="swiper-wrapper">
        \(typeNavigation(selected: selectedType, includingUnsupportedTypes: includingUnsupportedTypes))
        </ul>
        </div>
        </div>
        </div>

        \(navigation)

        \(content)
        <div id="mask" style="display:none;"></div>
        </body>
        </html>
        """
    }

    private static func typeNavigation(selected: ForumRankListType, includingUnsupportedTypes: Bool) -> String {
        func slide(_ type: ForumRankListType) -> String {
            type == selected ? "swiper-slide mon" : "swiper-slide"
        }
        let blog = includingUnsupportedTypes
            ? "\n<li class=\"swiper-slide\"><a href=\"misc.php?mod=ranklist&amp;type=blog&amp;view=hot&amp;orderby=thisweek&amp;mobile=2\">日志</a></li>"
            : ""
        let picture = includingUnsupportedTypes
            ? "\n<li class=\"swiper-slide\"><a href=\"misc.php?mod=ranklist&amp;type=picture&amp;view=hot&amp;orderby=thisweek&amp;mobile=2\">图片</a></li>"
            : ""
        return """
        <li class="swiper-slide"><a href="misc.php?mod=ranklist&amp;mobile=2">全部</a></li>
        <li class="\(slide(.member))"><a href="misc.php?mod=ranklist&amp;type=member&amp;mobile=2">用户</a></li>
        <li class="\(slide(.thread))"><a href="misc.php?mod=ranklist&amp;type=thread&amp;view=replies&amp;orderby=thisweek&amp;mobile=2">帖子</a></li>\(blog)
        <li class="\(slide(.poll))"><a href="misc.php?mod=ranklist&amp;type=poll&amp;view=heats&amp;orderby=thisweek&amp;mobile=2">投票</a></li>
        <li class="\(slide(.activity))"><a href="misc.php?mod=ranklist&amp;type=activity&amp;view=heats&amp;orderby=thismonth&amp;mobile=2">活动</a></li>\(picture)
        <li class="\(slide(.forum))"><a href="misc.php?mod=ranklist&amp;type=forum&amp;view=threads&amp;mobile=2">版块</a></li>
        """
    }

    private static func secondaryTabs(_ items: String) -> String {
        """
        <div class="dhnavs_box">
        <div id="dhnavs">
        <div id="dhnavs_li">
        <ul class="swiper-wrapper">
        \(items)
        </ul>
        </div>
        </div>
        </div>
        """
    }

    private static func rankClass(_ rank: Int) -> String {
        rank <= 3 ? "ranks ranks_\(rank)" : "ranks"
    }

    private static func threadRow(rank: Int, tid: String, title: String, uid: String, author: String, date: String) -> String {
        """
        <tr>
        <td class="icn"><span class="\(rankClass(rank))">\(rank)</span></td>
        <th><a href="forum.php?mod=viewthread&amp;tid=\(tid)&amp;mobile=2" target="_blank">\(title)</a></th>
        <td class="by">
        <cite><a href="home.php?mod=space&amp;uid=\(uid)&amp;mobile=2" target="_blank">\(author)</a></cite>
        <em>\(date)</em>
        </td>
        </tr>
        """
    }

    private static func boardRow(rank: Int, fid: String, name: String, count: Int) -> String {
        """
        <tr>
        <td class="icn" height="36"><span class="\(rankClass(rank))">\(rank)</span></td>
        <th><a href="forum.php?mod=forumdisplay&amp;fid=\(fid)&amp;mobile=2" target="_blank">\(name)</a></th>
        <td>
        \(count)</td>
        </tr>
        """
    }

    private static func pollItem(
        rank: Int,
        tid: String,
        title: String,
        uid: String,
        author: String,
        avatar: String,
        joins: Int,
        heat: Int,
        date: String
    ) -> String {
        """
        <li>
        <div class="t"><span class="\(rankClass(rank))">\(rank)</span></div>
        <div class="cl">
        <div class="u z">
        <a href="home.php?mod=space&amp;uid=\(uid)&amp;mobile=2" class="avt" target="_blank"><img src="\(avatar)" class="user_avatar"></a>
        <p class="mt10"><a href="home.php?mod=space&amp;uid=\(uid)&amp;mobile=2" target="_blank">\(author)</a></p>
        </div>
        <div class="s y">
        <a href="forum.php?mod=viewthread&amp;tid=\(tid)&amp;mobile=2" class="joins" target="_blank">
        <span>\(joins)</span>人参与
        </a>
        <a href="forum.php?mod=viewthread&amp;tid=\(tid)&amp;mobile=2" class="go" target="_blank">去投票</a>
        </div>
        <div class="c">
        <h4 class="h"><a href="forum.php?mod=viewthread&amp;tid=\(tid)&amp;mobile=2" target="_blank">\(title)</a></h4>
        <ol><li>选项甲@示例作品甲</li>
        <li>选项乙@示例作品乙</li>
        <li style="list-style-type: none;">...</li>
        </ol>
        <div class="mt10 xg1">
        热度 \(heat)<span class="pipe">|</span>
        \(date)</div>
        </div>
        </div>
        </li>
        """
    }

    private static func memberItem(
        rank: Int,
        uid: String,
        name: String,
        color: String,
        avatar: String,
        group: String?,
        stats: String
    ) -> String {
        let groupMarkup = group.map { "<font color=\"\(color)\">\($0)</font> " } ?? ""
        return """
        <dl class="bbda cl">
        <dd class="ranknum"><span class="\(rankClass(rank))">\(rank)</span></dd>
        <dd class="m avt"><a href="home.php?mod=space&amp;uid=\(uid)&amp;mobile=2" target="_blank" c="1"><img src="\(avatar)" class="user_avatar"></a></dd>
        <dt class="y">
        <p class="xw0"><a href="home.php?mod=space&amp;uid=\(uid)&amp;mobile=2" target="_blank">去串个门</a></p>
        <p class="xw0"><a href="home.php?mod=spacecp&amp;ac=poke&amp;op=send&amp;uid=\(uid)&amp;mobile=2" id="a_poke_\(uid)" class="dialog">打个招呼</a></p>
        <p class="xw0"><a href="home.php?mod=spacecp&amp;ac=pm&amp;op=showmsg&amp;handlekey=showmsg_\(uid)&amp;touid=\(uid)&amp;pmid=0&amp;daterange=2&amp;mobile=2" id="a_sendpm_\(uid)" class="dialog">发消息</a></p>
        <p class="xw0"><a href="home.php?mod=spacecp&amp;ac=friend&amp;op=add&amp;uid=\(uid)&amp;mobile=2" id="a_friend_\(uid)" class="dialog">加为好友</a></p></dt>
        <dt>
        <a href="home.php?mod=space&amp;uid=\(uid)&amp;mobile=2" target="_blank" style="color:\(color);">\(name)</a>
        </dt>
        <dd>
        <p>
        \(groupMarkup)\(stats)</p>

        </dd>
        </dl>
        """
    }
}
