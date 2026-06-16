import Foundation

extension String {
    func truncate(to length: Int, trailing: String = "…") -> String {
        if count <= length {
            return self
        }
        let index = self.index(startIndex, offsetBy: length)
        return String(self[..<index]) + trailing
    }
    
    func containsAny(_ strings: [String]) -> Bool {
        strings.contains { self.contains($0) }
    }
    
    func containsAnyCaseInsensitive(_ strings: [String]) -> Bool {
        let lower = lowercased()
        return strings.contains { lower.contains($0.lowercased()) }
    }
    
    func removingWhitespace() -> String {
        return components(separatedBy: .whitespaces).joined()
    }
    
    func removingNewlines() -> String {
        return replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: "")
    }
    
    var isEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: self)
    }
    
    var isURL: Bool {
        if let url = URL(string: self), let scheme = url.scheme {
            return ["http", "https"].contains(scheme.lowercased())
        }
        return false
    }
    
    func htmlToAttributedString() -> NSAttributedString? {
        guard let data = self.data(using: .utf8) else { return nil }
        do {
            return try NSAttributedString(data: data, options: [
                .documentType: NSAttributedString.DocumentType.html,
                .characterEncoding: String.Encoding.utf8.rawValue
            ], documentAttributes: nil)
        } catch {
            return nil
        }
    }
    
    func htmlToString() -> String {
        return htmlToAttributedString()?.string ?? self
    }
}
