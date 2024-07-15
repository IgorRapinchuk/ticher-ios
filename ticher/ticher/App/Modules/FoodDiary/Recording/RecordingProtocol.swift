

protocol RecordingProviderDelegate: AnyObject {
    func didTapBrandAndCountryView(type: BrandAndCountrySearchViewController.ScreenType)
    func didTapBarcode()
    func getBrands(search: String) -> TableSection?
}

protocol RecordingProtocol {
    var type: RecordingType { get set }
    func fields() -> [RecordingFields]
    func getTableSections(delegate: InputViewDelegate, id: Int?) -> TableSection
    func isSaveButtonEnabled() -> Bool
    func isValidField(id: Int?) -> Bool?
    func saveData(id: Int, text: String?)
    func saveDataWithId(fieldId: Int, selectId: Int?, text: String?)
    func clearData()
    func getQuickRecordData() -> CreateQuickFoodEventRecord
    func getCreateProduct() -> CreateProduct
    func saveBrand(brand: CreateBrand?)
    func savePublicValue(isPublic: Bool?)
}

extension RecordingProtocol {
    func getQuickRecordData() -> CreateQuickFoodEventRecord { CreateQuickFoodEventRecord() }
    func getCreateProduct() -> CreateProduct { CreateProduct() }
    func saveBrand(brand: CreateBrand?) {}
    func savePublicValue(isPublic: Bool?) {}
    func saveDataWithId(fieldId: Int, selectId: Int?, text: String?) {}
}
