//
//  SolarTermTests.swift
//  MenuBarCalendarTests
//
//  Created by DongQing on 2026/12/17.
//

import Foundation
import Testing
@testable import MenuBarCalendar

struct SolarTermTests {
    private let calendar = Calendar(identifier: .gregorian)

    // 香港天文台公历与农历日期对照表，日期按 MMdd 编码。
    @Test(arguments: [
        (2026, [105, 120, 204, 218, 305, 320, 405, 420, 505, 521, 605, 621,
                707, 723, 807, 823, 907, 923, 1008, 1023, 1107, 1122, 1207, 1222]),
        (2027, [105, 120, 204, 219, 306, 321, 405, 420, 506, 521, 606, 621,
                707, 723, 808, 823, 908, 923, 1008, 1023, 1107, 1122, 1207, 1222])
    ])
    func matchesAnnualCalendar(year: Int, dates: [Int]) throws {
        let names = [
            "小寒", "大寒", "立春", "雨水", "惊蛰", "春分", "清明", "谷雨",
            "立夏", "小满", "芒种", "夏至", "小暑", "大暑", "立秋", "处暑",
            "白露", "秋分", "寒露", "霜降", "立冬", "小雪", "大雪", "冬至"
        ]
        let expected = Dictionary(uniqueKeysWithValues: zip(dates, names))
        let lunar = LunarCalendarService()
        let first = try #require(calendar.date(from: DateComponents(year: year, month: 1, day: 1)))
        let days = try #require(calendar.range(of: .day, in: .year, for: first))
        for ordinal in days {
            let date = try #require(calendar.date(byAdding: .day, value: ordinal - 1, to: first))
            let key = calendar.component(.month, from: date) * 100 + calendar.component(.day, from: date)
            #expect(lunar.solarTerm(for: date) == expected[key], "Year \(year), MMdd \(key)")
        }
    }

    @Test(arguments: [
        (2026, 2, 18, "春节", "雨水"),
        (2026, 4, 5, "清明节", "清明节"),
        (2026, 6, 21, nil, "父亲节"),
        (2027, 8, 8, nil, "七夕"),
        (2027, 10, 8, nil, "重阳节")
    ])
    func keepsFestivalPriority(year: Int, month: Int, day: Int, holiday: String?, label: String) throws {
        let date = try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
        #expect(LunarCalendarService().secondaryText(for: date, holidayName: holiday) == label)
    }

    @Test(arguments: [2026, 2027])
    func decemberGridShowsWinterSolsticeOnlyOnThe22nd(year: Int) throws {
        let december = try #require(calendar.date(from: DateComponents(year: year, month: 12, day: 1)))
        let service = CalendarDataService(holidayService: HolidayService(), lunarService: LunarCalendarService())
        let grid = service.makeMonthDays(displayedMonth: december, selectedDate: nil, firstWeekday: 1)
        let solstice = grid.filter { $0.isInCurrentMonth && $0.secondaryText == "冬至" }
        #expect(solstice.map(\.solarDay) == [22])
    }

    // 覆盖历史历日、接近午夜的交节时刻和未内置节假日数据的年份。
    @Test(arguments: [
        (1901, 1, 6, "小寒"),
        (1917, 12, 7, "大雪"),
        (1979, 1, 21, "大寒"),
        (2014, 3, 6, "惊蛰"),
        (2021, 12, 21, "冬至"),
        (2028, 4, 4, "清明"),
        (2029, 2, 3, "立春"),
        (2051, 3, 20, "春分"),
        (2083, 2, 3, "立春"),
        (2084, 3, 19, "春分"),
        (2100, 12, 22, "冬至")
    ])
    func matchesPublishedDay(year: Int, month: Int, day: Int, name: String) throws {
        let lunar = LunarCalendarService()
        let date = try #require(calendar.date(from: DateComponents(year: year, month: month, day: day)))
        let previous = try #require(calendar.date(byAdding: .day, value: -1, to: date))
        let next = try #require(calendar.date(byAdding: .day, value: 1, to: date))
        #expect(lunar.solarTerm(for: previous) == nil)
        #expect(lunar.solarTerm(for: date) == name)
        #expect(lunar.solarTerm(for: next) == nil)
    }

    @Test
    func looksUpTermsAcrossYearBoundary() throws {
        let lunar = LunarCalendarService()
        let december = try #require(calendar.date(from: DateComponents(year: 2027, month: 12, day: 22)))
        let january = try #require(calendar.date(from: DateComponents(year: 2028, month: 1, day: 6)))
        #expect(lunar.solarTerm(for: december) == "冬至")
        #expect(lunar.solarTerm(for: january) == "小寒")
        #expect(lunar.solarTerm(for: december) == "冬至")
    }
}
