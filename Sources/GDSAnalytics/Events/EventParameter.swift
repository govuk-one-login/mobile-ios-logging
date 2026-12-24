public enum EventParameter: String, Sendable {
    case text
    case type
    case response
    case linkDomain = "link_domain"
    case external
    case reason
    case isError = "is_error"
}
