//
//  LunarCalendarService.swift
//  MenuBarCalendar
//
//  Created by DongQing on 2026/5/8.
//

import Foundation

/// Produces the small secondary label under each day, preferring holidays over lunar labels.
final class LunarCalendarService {
    private let lunarCalendar = Calendar(identifier: .chinese)
    private let gregorianCalendar = Calendar(identifier: .gregorian)

    func secondaryText(for date: Date, holidayName: String?) -> String {
        if let holidayName, shouldDisplayHolidayName(holidayName, on: date) {
            return holidayName
        }

        if let festival = traditionalFestival(for: date) {
            return festival
        }

        if let festival = commonGregorianFestival(for: date) {
            return festival
        }

        if let solarTerm = solarTerm(for: date) {
            return solarTerm
        }

        return lunarLabel(for: date)
    }

    private func shouldDisplayHolidayName(_ holidayName: String, on date: Date) -> Bool {
        guard !holidayName.isEmpty else {
            return false
        }

        if matchesFixedGregorianHoliday(holidayName, on: date) {
            return true
        }

        if traditionalFestival(for: date) == holidayName {
            return true
        }

        if holidayName == "清明节", solarTerm(for: date) == "清明" {
            return true
        }

        return false
    }

    private func matchesFixedGregorianHoliday(_ holidayName: String, on date: Date) -> Bool {
        let components = gregorianCalendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else {
            return false
        }

        return Self.fixedGregorianHolidays["\(month)-\(day)"] == holidayName
    }

    private func lunarLabel(for date: Date) -> String {
        let components = lunarCalendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else {
            return ""
        }

        if day == 1 {
            return Self.lunarMonths[normalized(month) - 1]
        }

        return Self.lunarDays[day - 1]
    }

    private func traditionalFestival(for date: Date) -> String? {
        let components = lunarCalendar.dateComponents([.month, .day], from: date)
        guard let month = components.month, let day = components.day else {
            return nil
        }

        return Self.traditionalFestivals["\(normalized(month))-\(day)"]
    }

    private func commonGregorianFestival(for date: Date) -> String? {
        let components = gregorianCalendar.dateComponents([.month, .day, .weekday], from: date)
        guard let month = components.month, let day = components.day, let weekday = components.weekday else {
            return nil
        }

        if month == 5, weekday == 1, weekOfMonth(forDay: day) == 2 {
            return "母亲节"
        }

        if month == 6, weekday == 1, weekOfMonth(forDay: day) == 3 {
            return "父亲节"
        }

        return Self.commonGregorianFestivals["\(month)-\(day)"]
    }

    func solarTerm(for date: Date) -> String? {
        let components = gregorianCalendar.dateComponents([.year, .month, .day], from: date)
        guard let year = components.year, let month = components.month, let day = components.day else {
            return nil
        }

        let index = month - 1
        let names = Self.solarTermNames[index]
        let days = Self.solarTermDays[year]?[index] ?? approximateSolarTermDays(year: year, month: month)
        switch day {
        case days.first: return names.first
        case days.second: return names.second
        default: return nil
        }
    }

    // Keep the previous estimates for years without a published table in the app.
    private func approximateSolarTermDays(year: Int, month: Int) -> (first: Int, second: Int) {
        guard month == 4 else { return Self.defaultSolarTermDays[month - 1] }
        let yearInCentury = year % 100
        let qingming = Int(Double(yearInCentury) * 0.2422 + 4.81) - yearInCentury / 4
        return (qingming, 20)
    }

    private func weekOfMonth(forDay day: Int) -> Int {
        ((day - 1) / 7) + 1
    }

    private func normalized(_ lunarMonth: Int) -> Int {
        // Foundation represents leap lunar months with a negative month value.
        abs(lunarMonth)
    }

    private static let lunarMonths = [
        "正月", "二月", "三月", "四月", "五月", "六月",
        "七月", "八月", "九月", "十月", "冬月", "腊月"
    ]

    private static let lunarDays = [
        "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
        "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
        "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
    ]

    private static let traditionalFestivals: [String: String] = [
        "1-1": "春节",
        "1-15": "元宵节",
        "5-5": "端午节",
        "7-7": "七夕",
        "8-15": "中秋节",
        "9-9": "重阳节",
        "12-8": "腊八节",
        "12-23": "小年"
    ]

    private static let fixedGregorianHolidays: [String: String] = [
        "1-1": "元旦",
        "5-1": "劳动节",
        "10-1": "国庆节"
    ]

    private static let commonGregorianFestivals: [String: String] = [
        "2-14": "情人节",
        "3-8": "妇女节",
        "3-12": "植树节",
        "5-4": "青年节",
        "6-1": "儿童节",
        "7-1": "建党节",
        "8-1": "建军节",
        "9-10": "教师节",
        "12-24": "平安夜",
        "12-25": "圣诞节"
    ]

    private static let solarTermNames: [(first: String, second: String)] = [
        ("小寒", "大寒"), ("立春", "雨水"), ("惊蛰", "春分"), ("清明", "谷雨"),
        ("立夏", "小满"), ("芒种", "夏至"), ("小暑", "大暑"), ("立秋", "处暑"),
        ("白露", "秋分"), ("寒露", "霜降"), ("立冬", "小雪"), ("大雪", "冬至")
    ]

    // 香港天文台公历与农历日期对照表，按公历月份列出两个节气的日号。
    // https://www.hko.gov.hk/sc/gts/time/conversion.htm
    private static let solarTermDays: [Int: [(first: Int, second: Int)]] = [
        2026: [
            (5, 20), (4, 18), (5, 20), (5, 20), (5, 21), (5, 21),
            (7, 23), (7, 23), (7, 23), (8, 23), (7, 22), (7, 22)
        ],
        2027: [
            (5, 20), (4, 19), (6, 21), (5, 20), (6, 21), (6, 21),
            (7, 23), (8, 23), (8, 23), (8, 23), (7, 22), (7, 22)
        ]
    ]

    private static let defaultSolarTermDays = [
        (5, 20), (4, 19), (5, 20), (5, 20), (5, 21), (5, 21),
        (7, 22), (7, 23), (7, 23), (8, 23), (7, 22), (7, 21)
    ]
}
