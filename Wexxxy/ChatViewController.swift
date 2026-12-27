import UIKit

final class ChatViewController: UIViewController, UITextViewDelegate {
    private let store = ChatStore.shared
    private var chatID: String
    private let messagesStack = UIStackView()
    private let scrollView = UIScrollView()
    private let input = UITextView()
    private var composerBottom: NSLayoutConstraint!
    private let speech = SpeechInputController()
    private var permissionOverlay: UIView?
    private var sending = false

    init(chatID: String? = nil) {
        let existing = chatID.flatMap { ChatStore.shared.chat(withID: $0) }
        let chat = existing ?? ChatStore.shared.chats.first ?? ChatStore.shared.createChat()
        self.chatID = chat.id
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(white: 0.84, alpha: 1)
        buildInterface(); renderMessages(animated: false)
        speech.onTranscript = { [weak self] text in self?.input.text = text }
        speech.onError = { [weak self] text in self?.showAlert(text) }
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardChanged(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        if !UserDefaults.standard.bool(forKey: "wexxxy.micCardSeen") { DispatchQueue.main.asyncAfter(deadline: .now()+0.35) { self.showMicrophoneCard() } }
    }

    private func buildInterface() {
        let background = UIView(); background.translatesAutoresizingMaskIntoConstraints = false; background.backgroundColor = UIColor(white: 0.80, alpha: 1); view.addSubview(background); background.pinEdges(to: view)
        let header = UIView(); header.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(header)
        let title = makeTextLabel("wexxxy", size: 25, weight: .bold)
        let subtitle = makeTextLabel("private ai chat", size: 11, weight: .medium, color: WexxxyStyle.muted)
        let titleStack = UIStackView(arrangedSubviews: [title, subtitle]); titleStack.axis = .vertical; titleStack.spacing = 1; titleStack.translatesAutoresizingMaskIntoConstraints = false; header.addSubview(titleStack)
        let chatsButton = smallButton("chats", action: #selector(openChats)); let settingsButton = smallButton("settings", action: #selector(openSettings)); let newButton = smallButton("new", action: #selector(newChat))
        let actions = UIStackView(arrangedSubviews: [chatsButton, settingsButton, newButton]); actions.axis = .horizontal; actions.spacing = 6; actions.translatesAutoresizingMaskIntoConstraints = false; header.addSubview(actions)
        let searchCard = GlassCardView(cornerRadius: 18); searchCard.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(searchCard)
        let searchIcon = IconView(.search, size: 18); searchIcon.tint = WexxxyStyle.muted; searchIcon.translatesAutoresizingMaskIntoConstraints = false; searchCard.contentView.addSubview(searchIcon)
        let searchLabel = makeTextLabel("search chats", size: 14, color: WexxxyStyle.muted); searchLabel.translatesAutoresizingMaskIntoConstraints = false; searchCard.contentView.addSubview(searchLabel)
        let searchTap = UIButton(type: .custom); searchTap.translatesAutoresizingMaskIntoConstraints = false; searchCard.contentView.addSubview(searchTap); searchTap.addTarget(self, action: #selector(openChats), for: .touchUpInside)
        scrollView.translatesAutoresizingMaskIntoConstraints = false; scrollView.alwaysBounceVertical = true; scrollView.keyboardDismissMode = .interactive; view.addSubview(scrollView)
        messagesStack.axis = .vertical; messagesStack.spacing = 12; messagesStack.alignment = .fill; messagesStack.translatesAutoresizingMaskIntoConstraints = false; scrollView.addSubview(messagesStack)
        let composer = GlassCardView(cornerRadius: 23); composer.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(composer)
        input.translatesAutoresizingMaskIntoConstraints = false; input.delegate = self; input.font = UIFont.systemFont(ofSize: 16); input.textColor = WexxxyStyle.text; input.backgroundColor = .clear; input.isScrollEnabled = false; input.text = ""; input.returnKeyType = .default; input.autocorrectionType = .yes; input.textContainerInset = UIEdgeInsets(top: 10, left: 3, bottom: 10, right: 3); composer.contentView.addSubview(input)
        let mic = iconButton(.microphone, target: self, action: #selector(micTapped)); let send = iconButton(.plus, target: self, action: #selector(sendTapped)); composer.contentView.addSubview(mic); composer.contentView.addSubview(send)
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor,constant:8), header.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:18), header.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-18), header.heightAnchor.constraint(equalToConstant:48),
            titleStack.leadingAnchor.constraint(equalTo:header.leadingAnchor), titleStack.centerYAnchor.constraint(equalTo:header.centerYAnchor), actions.trailingAnchor.constraint(equalTo:header.trailingAnchor), actions.centerYAnchor.constraint(equalTo:header.centerYAnchor),
            searchCard.topAnchor.constraint(equalTo:header.bottomAnchor,constant:12), searchCard.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:18), searchCard.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-18), searchCard.heightAnchor.constraint(equalToConstant:44),
            searchIcon.leadingAnchor.constraint(equalTo:searchCard.contentView.leadingAnchor,constant:14), searchIcon.centerYAnchor.constraint(equalTo:searchCard.contentView.centerYAnchor), searchLabel.leadingAnchor.constraint(equalTo:searchIcon.trailingAnchor,constant:10), searchLabel.centerYAnchor.constraint(equalTo:searchIcon.centerYAnchor), searchTap.leadingAnchor.constraint(equalTo:searchCard.leadingAnchor), searchTap.trailingAnchor.constraint(equalTo:searchCard.trailingAnchor), searchTap.topAnchor.constraint(equalTo:searchCard.topAnchor), searchTap.bottomAnchor.constraint(equalTo:searchCard.bottomAnchor),
            scrollView.topAnchor.constraint(equalTo:searchCard.bottomAnchor,constant:14), scrollView.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:18), scrollView.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-18),
            messagesStack.leadingAnchor.constraint(equalTo:scrollView.contentLayoutGuide.leadingAnchor), messagesStack.trailingAnchor.constraint(equalTo:scrollView.contentLayoutGuide.trailingAnchor), messagesStack.topAnchor.constraint(equalTo:scrollView.contentLayoutGuide.topAnchor,constant:4), messagesStack.bottomAnchor.constraint(equalTo:scrollView.contentLayoutGuide.bottomAnchor,constant:-8), messagesStack.widthAnchor.constraint(equalTo:scrollView.frameLayoutGuide.widthAnchor),
            composer.topAnchor.constraint(greaterThanOrEqualTo:scrollView.bottomAnchor,constant:8), composer.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:14), composer.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-14), composer.heightAnchor.constraint(greaterThanOrEqualToConstant:54),
            input.leadingAnchor.constraint(equalTo:composer.contentView.leadingAnchor,constant:12), input.topAnchor.constraint(equalTo:composer.contentView.topAnchor,constant:4), input.bottomAnchor.constraint(equalTo:composer.contentView.bottomAnchor,constant:-4), input.heightAnchor.constraint(greaterThanOrEqualToConstant:44),
            mic.leadingAnchor.constraint(equalTo:input.trailingAnchor,constant:3), mic.centerYAnchor.constraint(equalTo:composer.contentView.centerYAnchor), mic.widthAnchor.constraint(equalToConstant:42), mic.heightAnchor.constraint(equalToConstant:42),
            send.leadingAnchor.constraint(equalTo:mic.trailingAnchor,constant:1), send.trailingAnchor.constraint(equalTo:composer.contentView.trailingAnchor,constant:-5), send.centerYAnchor.constraint(equalTo:composer.contentView.centerYAnchor), send.widthAnchor.constraint(equalToConstant:42), send.heightAnchor.constraint(equalToConstant:42)
        ])
        composerBottom = composer.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor,constant:-9); composerBottom.isActive = true
        scrollView.bottomAnchor.constraint(equalTo:composer.topAnchor,constant:-10).isActive = true
    }

    private func smallButton(_ title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .system); button.setTitle(title, for: .normal); button.setTitleColor(WexxxyStyle.text, for: .normal); button.titleLabel?.font = UIFont.systemFont(ofSize: 11, weight: .semibold); button.backgroundColor = UIColor.white.withAlphaComponent(0.55); button.layer.cornerRadius = 12; button.contentEdgeInsets = UIEdgeInsets(top:7,left:9,bottom:7,right:9); button.addTarget(self, action: action, for: .touchUpInside); return button
    }

    private func iconButton(_ kind: IconView.Kind, target: Any?, action: Selector) -> UIButton {
        let button = UIButton(type: .custom); button.backgroundColor = UIColor.white.withAlphaComponent(0.45); button.layer.cornerRadius = 19; let icon = IconView(kind, size: 20); icon.tint = WexxxyStyle.text; icon.isUserInteractionEnabled = false; icon.translatesAutoresizingMaskIntoConstraints = false; button.addSubview(icon); NSLayoutConstraint.activate([icon.centerXAnchor.constraint(equalTo:button.centerXAnchor),icon.centerYAnchor.constraint(equalTo:button.centerYAnchor),icon.widthAnchor.constraint(equalToConstant:20),icon.heightAnchor.constraint(equalToConstant:20)]); button.addTarget(target, action: action, for: .touchUpInside); return button
    }

    @objc private func keyboardChanged(_ note: Notification) {
        guard let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let local = view.convert(frame, from: nil); let overlap = max(0, view.bounds.maxY - local.minY - view.safeAreaInsets.bottom)
        composerBottom.constant = -9 - overlap
        let duration = note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        UIView.animate(withDuration: duration) { self.view.layoutIfNeeded() }
    }

    private func renderMessages(animated: Bool) {
        messagesStack.arrangedSubviews.forEach { messagesStack.removeArrangedSubview($0); $0.removeFromSuperview() }
        guard let chat = store.chat(withID: chatID) else { return }
        if chat.messages.isEmpty {
            let welcome = GlassCardView(cornerRadius:20); let label = makeTextLabel("start a conversation",size:15,weight:.medium,color:WexxxyStyle.muted); label.textAlignment = .center; label.translatesAutoresizingMaskIntoConstraints = false; welcome.contentView.addSubview(label); NSLayoutConstraint.activate([label.leadingAnchor.constraint(equalTo:welcome.contentView.leadingAnchor,constant:16),label.trailingAnchor.constraint(equalTo:welcome.contentView.trailingAnchor,constant:-16),label.topAnchor.constraint(equalTo:welcome.contentView.topAnchor,constant:18),label.bottomAnchor.constraint(equalTo:welcome.contentView.bottomAnchor,constant:-18)]); messagesStack.addArrangedSubview(welcome)
        } else {
            for message in chat.messages { messagesStack.addArrangedSubview(messageBubble(message)) }
        }
        if animated {
            messagesStack.alpha = 0.45; messagesStack.transform = CGAffineTransform(translationX: 0, y: 8)
            UIView.animate(withDuration:0.48,delay:0,usingSpringWithDamping:0.82,initialSpringVelocity:0.35,options:.allowUserInteraction,animations:{self.messagesStack.alpha = 1;self.messagesStack.transform = .identity},completion:nil)
        }
        DispatchQueue.main.async { self.scrollView.layoutIfNeeded(); self.scrollView.setContentOffset(CGPoint(x:0,y:max(0,self.scrollView.contentSize.height-self.scrollView.bounds.height)),animated:animated) }
    }

    private func messageBubble(_ message: ChatMessage) -> UIView {
        let card = GlassCardView(cornerRadius:18); let role = makeTextLabel(message.role == "user" ? "you" : "wexxxy",size:10,weight:.bold,color:WexxxyStyle.muted); let body = makeTextLabel(message.content,size:15,weight:.regular,color:WexxxyStyle.text)
        let stack = UIStackView(arrangedSubviews:[role,body]); stack.axis = .vertical; stack.spacing = 5; stack.translatesAutoresizingMaskIntoConstraints = false; card.contentView.addSubview(stack)
        NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo:card.contentView.leadingAnchor,constant:14),stack.trailingAnchor.constraint(equalTo:card.contentView.trailingAnchor,constant:-14),stack.topAnchor.constraint(equalTo:card.contentView.topAnchor,constant:12),stack.bottomAnchor.constraint(equalTo:card.contentView.bottomAnchor,constant:-12)])
        if message.role == "user" { card.backgroundColor = UIColor.white.withAlphaComponent(0.30) }
        return card
    }

    @objc private func sendTapped() {
        let text = input.text.trimmingCharacters(in:.whitespacesAndNewlines); guard !text.isEmpty, !sending else { return }
        input.text = ""; view.endEditing(true); sending = true
        let userMessage = ChatMessage(role:"user",content:text); store.append(userMessage,to:chatID); renderMessages(animated:true)
        let history = store.chat(withID:chatID)?.messages ?? [userMessage]
        APIClient.shared.send(messages:history,configuration:store.configuration) { [weak self] result in
            guard let self = self else { return }; self.sending = false
            switch result {
            case .success(let reply): self.store.append(ChatMessage(role:"assistant",content:reply),to:self.chatID); self.renderMessages(animated:true)
            case .failure(let error): self.store.append(ChatMessage(role:"assistant",content:"error: \(error.localizedDescription)"),to:self.chatID); self.renderMessages(animated:true)
            }
        }
    }

    @objc private func micTapped() { speech.start() }
    @objc private func openChats() { navigationController?.pushViewController(ChatsViewController(),animated:true) }
    @objc private func openSettings() { navigationController?.pushViewController(SettingsViewController(),animated:true) }
    @objc private func newChat() {
        let chat = store.createChat(); chatID = chat.id; renderMessages(animated:true)
    }
    func selectChat(_ id: String) { chatID = id; renderMessages(animated:true) }

    private func showMicrophoneCard() {
        let overlay = UIView(); overlay.backgroundColor = UIColor.black.withAlphaComponent(0.26); overlay.alpha = 0; overlay.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(overlay); overlay.pinEdges(to:view); permissionOverlay = overlay
        let card = GlassCardView(cornerRadius:25); card.translatesAutoresizingMaskIntoConstraints = false; overlay.addSubview(card)
        let icon = IconView(.microphone,size:28); icon.translatesAutoresizingMaskIntoConstraints = false; let message = makeTextLabel("messages would like to access the microphone",size:17,weight:.semibold); message.textAlignment = .center
        let allow = UIButton(type:.system); allow.setTitle("ok",for:.normal); allow.setTitleColor(.white,for:.normal); allow.titleLabel?.font = UIFont.systemFont(ofSize:15,weight:.bold); allow.backgroundColor = UIColor(white:0.20,alpha:1); allow.layer.cornerRadius = 14; allow.addTarget(self,action:#selector(permissionAllowed),for:.touchUpInside)
        let deny = UIButton(type:.system); deny.setTitle("don't allow",for:.normal); deny.setTitleColor(WexxxyStyle.text,for:.normal); deny.titleLabel?.font = UIFont.systemFont(ofSize:15,weight:.semibold); deny.backgroundColor = UIColor.white.withAlphaComponent(0.58); deny.layer.cornerRadius = 14; deny.addTarget(self,action:#selector(permissionDenied),for:.touchUpInside)
        let buttons = UIStackView(arrangedSubviews:[deny,allow]); buttons.axis = .horizontal; buttons.spacing = 10; buttons.distribution = .fillEqually
        let stack = UIStackView(arrangedSubviews:[icon,message,buttons]); stack.axis = .vertical; stack.alignment = .center; stack.spacing = 17; stack.translatesAutoresizingMaskIntoConstraints = false; card.contentView.addSubview(stack)
        NSLayoutConstraint.activate([card.centerXAnchor.constraint(equalTo:overlay.centerXAnchor),card.centerYAnchor.constraint(equalTo:overlay.centerYAnchor),card.leadingAnchor.constraint(equalTo:overlay.leadingAnchor,constant:34),card.trailingAnchor.constraint(equalTo:overlay.trailingAnchor,constant:-34),stack.leadingAnchor.constraint(equalTo:card.contentView.leadingAnchor,constant:20),stack.trailingAnchor.constraint(equalTo:card.contentView.trailingAnchor,constant:-20),stack.topAnchor.constraint(equalTo:card.contentView.topAnchor,constant:22),stack.bottomAnchor.constraint(equalTo:card.contentView.bottomAnchor,constant:-20),icon.widthAnchor.constraint(equalToConstant:28),icon.heightAnchor.constraint(equalToConstant:28),buttons.widthAnchor.constraint(equalTo:stack.widthAnchor),allow.heightAnchor.constraint(equalToConstant:42),deny.heightAnchor.constraint(equalToConstant:42)])
        card.transform = CGAffineTransform(scaleX:0.9,y:0.9)
        UIView.animate(withDuration:0.5,delay:0,usingSpringWithDamping:0.78,initialSpringVelocity:0.45,options:.allowUserInteraction,animations:{overlay.alpha = 1;card.transform = .identity},completion:nil)
    }

    @objc private func permissionAllowed() { UserDefaults.standard.set(true,forKey:"wexxxy.micCardSeen"); dismissPermissionCard(); speech.start() }
    @objc private func permissionDenied() { UserDefaults.standard.set(true,forKey:"wexxxy.micCardSeen"); dismissPermissionCard() }
    private func dismissPermissionCard() {
        guard let overlay = permissionOverlay else { return }; UIView.animate(withDuration:0.34,delay:0,usingSpringWithDamping:0.88,initialSpringVelocity:0.5,options:.beginFromCurrentState,animations:{overlay.alpha = 0;overlay.transform = CGAffineTransform(scaleX:0.94,y:0.94)},completion:{_ in overlay.removeFromSuperview()}); permissionOverlay = nil
    }
    private func showAlert(_ message: String) { let alert = UIAlertController(title:"voice input",message:message,preferredStyle:.alert); alert.addAction(UIAlertAction(title:"ok",style:.default)); present(alert,animated:true) }
    deinit { NotificationCenter.default.removeObserver(self); speech.stop() }
}
