import Foundation

struct Day: Codable {
    let date: Date
    let given: Int
    let kept: Int
}

let fileURL = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("promises.json")

let formatter = DateFormatter()
formatter.dateFormat = "dd.MM.yy"

func load(from fileURL: URL) -> [Day] {
    guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
    do {
        return try JSONDecoder().decode([Day].self, from: Data(contentsOf: fileURL))
    } catch {

        print("Не получилось прочитать \(fileURL.path): \(error)")
        exit(1)
    }
}

func askNumber(_ question: String, max: Int = 1000) -> Int {
    while true {
        print(question, terminator: " ")
        guard let line = readLine() else { exit(0) }
        if let n = Int(line.trimmingCharacters(in: .whitespaces)), (0...max).contains(n) {
            return n
        }
        print("Введи целое число от 0 до \(max).")
    }
}

func percent(_ kept: Int, _ given: Int) -> Int {
    Int((Double(kept) / Double(given) * 100).rounded())
}

func bar(_ kept: Int, _ given: Int) -> String {
    let filled = Int((Double(kept) / Double(given) * 10).rounded())
    return String(repeating: "█", count: filled)
        + String(repeating: "░", count: 10 - filled)
}

var days = load(from: fileURL)
let today = Date()
let todayText = formatter.string(from: today)
let todayIndex = days.firstIndex { Calendar.current.isDate($0.date, inSameDayAs: today) }

print("Счётчик обещаний, \(todayText)\n")

var shouldAsk = true
if let i = todayIndex {
    print("Сегодня уже записано: \(days[i].kept) из \(days[i].given). Обновить? (да/нет)", terminator: " ")
    let answer = readLine()?.trimmingCharacters(in: .whitespaces).lowercased()
    shouldAsk = answer == "да" || answer == "д"
}

if shouldAsk {
    let given = askNumber("Сколько обещаний ты дала на сегодня?")
    if given == 0 {
        print("Обещаний не было, ничего не меняю.")
    } else {
        let kept = askNumber("Сколько из них выполнила?", max: given)
        let entry = Day(date: today, given: given, kept: kept)
        if let i = todayIndex {
            days[i] = entry
        } else {
            days.append(entry)
        }
        do {
            try JSONEncoder().encode(days).write(to: fileURL, options: .atomic)
        } catch {
            print("Не получилось сохранить: \(error)")
            exit(1)
        }
        print("\nСегодня: \(kept) из \(given) (\(percent(kept, given))%)")
    }
}

if !days.isEmpty {
    print("")
    for day in days.sorted(by: { $0.date < $1.date }) {
        print("\(formatter.string(from: day.date))  \(bar(day.kept, day.given))  \(percent(day.kept, day.given))%  (\(day.kept) из \(day.given))")
    }
    let given = days.reduce(0) { $0 + $1.given }
    let kept = days.reduce(0) { $0 + $1.kept }
    print("\nОбщий прогресс: \(kept) из \(given) (\(percent(kept, given))%)")
}
