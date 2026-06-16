import Foundation

extension Date {
    func formattedTime() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: self)
    }
    
    func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: self)
    }
    
    func formattedDateTime() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.string(from: self)
    }
    
    func isToday() -> Bool {
        let calendar = Calendar.current
        return calendar.isDateInToday(self)
    }
    
    func isYesterday() -> Bool {
        let calendar = Calendar.current
        return calendar.isDateInYesterday(self)
    }
    
    func daysAgo() -> Int {
        let calendar = Calendar.current
        let today = Date()
        let components = calendar.dateComponents([.day], from: self, to: today)
        return components.day ?? 0
    }
    
    func relativeTime() -> String {
        let days = daysAgo()
        
        if days == 0 {
            return "今天 " + formattedTime()
        } else if days == 1 {
            return "昨天 " + formattedTime()
        } else if days < 7 {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "zh_CN")
            formatter.dateFormat = "EEEE HH:mm"
            return formatter.string(from: self)
        } else {
            return formattedDate() + " " + formattedTime()
        }
    }
    
    func formattedShortTime() -> String {
        let now = Date()
        let diff = now.timeIntervalSince(self)
        if diff < 60 {
            return "刚刚"
        } else if diff < 3600 {
            return "\(Int(diff / 60))分钟前"
        } else if diff < 86400 {
            return "\(Int(diff / 3600))小时前"
        } else if diff < 86400 * 7 {
            return "\(Int(diff / 86400))天前"
        } else {
            return formattedDate()
        }
    }
}
