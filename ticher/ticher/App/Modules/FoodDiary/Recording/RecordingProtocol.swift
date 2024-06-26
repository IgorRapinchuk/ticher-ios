

protocol RecordingProviderDelegate: AnyObject {
    
}

protocol RecordingProtocol {
    var type: RecordingType { get set }
    func fields() -> [RecordingFields]
    func getTableSections(delegate: InputViewDelegate, id: Int?) -> TableSection
    func isSaveButtonEnabled() -> Bool
    func isValidField(id: Int?) -> Bool?
    func saveData(id: Int, text: String)
    func clearData()
}
