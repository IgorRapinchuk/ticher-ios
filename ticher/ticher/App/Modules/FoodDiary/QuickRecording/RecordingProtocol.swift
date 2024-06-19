

protocol RecordingProviderDelegate: AnyObject {
    
}

protocol RecordingProtocol {
    func getType() -> RecordingType
    func fields() -> [RecordingFields]
    func getTableSections(delegate: InputViewDelegate, id: Int?) -> [TableSection]
    func isSaveButtonEnabled() -> Bool
    func isValidField(id: Int?) -> Bool?
    func saveData(id: Int, text: String)
    func clearData()
}
