
import UIKit
import Moya
import AuthenticationServices
import FloatingPanel


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .black,
            barTintColor: .white,
            textColor: .black,
            isTranslucent: true,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

protocol CommentInputModalViewDelegate: AnyObject {
    func heightUpdate(to: CGFloat)
}


final class CommentInputModalViewController: UIViewController {
    // MARK: - Types
     
    // MARK: - Subview Properties
    
    private lazy var imagePickerController = UIImagePickerController().then {
        $0.delegate = self
        $0.sourceType = .photoLibrary
        $0.allowsEditing = true
    }
    
    private let contentView = CommentInputModalView()
    private let answerViewModel: CommentInputAnswerModalView.ViewModel?
    private var attachImage: UIImage?
    private var textComment: String
    
    // MARK: - Init
    
    init(
        answerViewModel: CommentInputAnswerModalView.ViewModel?,
        attachImage: UIImage?,
        textComment: String
    ){
        self.answerViewModel = answerViewModel
        self.attachImage = attachImage
        self.textComment = textComment
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    weak var delegate: CommentInputModalViewDelegate?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: CommentInputModalView.ViewModel(
            answerViewModel: answerViewModel,
            attachImage: attachImage,
            textComment: textComment
        ))
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
}

extension CommentInputModalViewController: CommentInputModalViewEventsRespondable {
    func attachButtonTapped() {
        present(imagePickerController, animated: true)
    }
    
    func sendTapped() {
        
    }
    
    func textInputed(text: String) {
        textComment = text
    }
    
    func attachCloseTapped() {
        attachImage = nil
        contentView.configure(with: CommentInputModalView.ViewModel(
            answerViewModel: answerViewModel,
            attachImage: attachImage,
            textComment: textComment
        ))
    }
    
    func heightUpdate(to value: CGFloat) {
        delegate?.heightUpdate(to: value)
    }
}

// MARK: - UIImagePickerControllerDelegate

extension CommentInputModalViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.editedImage] as? UIImage
            ?? info[UIImagePickerController.InfoKey.originalImage] as? UIImage,
           let imageURL = info[UIImagePickerController.InfoKey.imageURL] as? URL {
            attachImage = pickedImage
            contentView.configure(with: CommentInputModalView.ViewModel(
                answerViewModel: answerViewModel,
                attachImage: attachImage,
                textComment: textComment
            ))
            dismiss(animated: true)
        }
    }
}


