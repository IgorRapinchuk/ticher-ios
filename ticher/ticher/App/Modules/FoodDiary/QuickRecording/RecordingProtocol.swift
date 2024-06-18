

protocol RecordingProviderDelegate: AnyObject {
    
}

protocol RecordingProtocol {
    func getType() -> RecordingType
    func fields() -> [RecordingFields]
    func getTableSections(delegate: InputViewDelegate) -> [TableSection]
    func isSaveButtonEnabled(id: Int) -> Bool
    func isValidField(id: Int) -> Bool?
    func saveData(id: Int, text: String)
    func clearData()
}
