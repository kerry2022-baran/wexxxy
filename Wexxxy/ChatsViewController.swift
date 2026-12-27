import UIKit

final class ChatsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {
    private let store = ChatStore.shared
    private let table = UITableView(frame:.zero,style:.plain)
    private let searchField = UITextField()
    private var query = ""
    private var results: [ChatRecord] { let all = store.chats; guard !query.isEmpty else { return all }; return all.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.messages.contains { $0.content.localizedCaseInsensitiveContains(query) } } }

    override func viewDidLoad() {
        super.viewDidLoad(); view.backgroundColor = UIColor(white:0.82,alpha:1)
        let title = makeTextLabel("chats",size:26,weight:.bold); title.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(title)
        let close = UIButton(type:.system); close.setTitle("done",for:.normal); close.setTitleColor(WexxxyStyle.text,for:.normal); close.titleLabel?.font = UIFont.systemFont(ofSize:14,weight:.semibold); close.translatesAutoresizingMaskIntoConstraints = false; close.addTarget(self,action:#selector(closeScreen),for:.touchUpInside); view.addSubview(close)
        let search = GlassCardView(cornerRadius:17); search.translatesAutoresizingMaskIntoConstraints = false; view.addSubview(search); let icon = IconView(.search,size:18); icon.translatesAutoresizingMaskIntoConstraints = false; search.contentView.addSubview(icon)
        searchField.placeholder = "search chats"; searchField.font = UIFont.systemFont(ofSize:15); searchField.textColor = WexxxyStyle.text; searchField.delegate = self; searchField.addTarget(self,action:#selector(searchChanged),for:.editingChanged); searchField.translatesAutoresizingMaskIntoConstraints = false; search.contentView.addSubview(searchField)
        table.translatesAutoresizingMaskIntoConstraints = false; table.backgroundColor = .clear; table.separatorStyle = .none; table.dataSource = self; table.delegate = self; table.register(ChatCell.self,forCellReuseIdentifier:"chat"); view.addSubview(table)
        NSLayoutConstraint.activate([title.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:20),title.topAnchor.constraint(equalTo:view.safeAreaLayoutGuide.topAnchor,constant:10),close.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-20),close.centerYAnchor.constraint(equalTo:title.centerYAnchor),search.topAnchor.constraint(equalTo:title.bottomAnchor,constant:16),search.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:18),search.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-18),search.heightAnchor.constraint(equalToConstant:46),icon.leadingAnchor.constraint(equalTo:search.contentView.leadingAnchor,constant:14),icon.centerYAnchor.constraint(equalTo:search.contentView.centerYAnchor),searchField.leadingAnchor.constraint(equalTo:icon.trailingAnchor,constant:10),searchField.trailingAnchor.constraint(equalTo:search.contentView.trailingAnchor,constant:-12),searchField.topAnchor.constraint(equalTo:search.contentView.topAnchor),searchField.bottomAnchor.constraint(equalTo:search.contentView.bottomAnchor),table.topAnchor.constraint(equalTo:search.bottomAnchor,constant:10),table.leadingAnchor.constraint(equalTo:view.leadingAnchor,constant:10),table.trailingAnchor.constraint(equalTo:view.trailingAnchor,constant:-10),table.bottomAnchor.constraint(equalTo:view.safeAreaLayoutGuide.bottomAnchor)])
    }
    @objc private func closeScreen(){navigationController?.popViewController(animated:true)}
    @objc private func searchChanged(){query = searchField.text ?? "";table.reloadData()}
    func tableView(_ tableView:UITableView,numberOfRowsInSection section:Int)->Int { results.count }
    func tableView(_ tableView:UITableView,cellForRowAt indexPath:IndexPath)->UITableViewCell { let cell = tableView.dequeueReusableCell(withIdentifier:"chat",for:indexPath) as! ChatCell; cell.configure(results[indexPath.row]); return cell }
    func tableView(_ tableView:UITableView,didSelectRowAt indexPath:IndexPath) { let chat = results[indexPath.row]; let controller = ChatViewController(chatID:chat.id); navigationController?.setViewControllers([controller],animated:false) }
    func tableView(_ tableView:UITableView,editingStyleForRowAt indexPath:IndexPath)->UITableViewCell.EditingStyle {.none}
    func tableView(_ tableView:UITableView,shouldHighlightRowAt indexPath:IndexPath)->Bool { true }
    func tableView(_ tableView:UITableView,editActionsForRowAt indexPath:IndexPath)->[UITableViewRowAction]? { let rename = UITableViewRowAction(style:.normal,title:"rename"){[weak self] _,_ in self?.renameChat(self?.results[indexPath.row])}; rename.backgroundColor = UIColor(white:0.28,alpha:1); return [rename] }
    private func renameChat(_ chat:ChatRecord?) { guard let chat = chat else{return}; let alert = UIAlertController(title:"rename chat",message:nil,preferredStyle:.alert); alert.addTextField{ $0.text = chat.title; $0.autocapitalizationType = .sentences }; alert.addAction(UIAlertAction(title:"cancel",style:.cancel)); alert.addAction(UIAlertAction(title:"save",style:.default){[weak self] _ in self?.store.rename(chat.id,to:alert.textFields?.first?.text ?? "");self?.table.reloadData()}); present(alert,animated:true) }
}

private final class ChatCell:UITableViewCell {
    private let card = GlassCardView(cornerRadius:17); private let title = makeTextLabel("",size:15,weight:.semibold); private let preview = makeTextLabel("",size:12,color:WexxxyStyle.muted)
    override init(style:UITableViewCell.CellStyle,reuseIdentifier:String?){super.init(style:style,reuseIdentifier:reuseIdentifier);backgroundColor = .clear;selectionStyle = .none;card.translatesAutoresizingMaskIntoConstraints = false;contentView.addSubview(card);let stack = UIStackView(arrangedSubviews:[title,preview]);stack.axis = .vertical;stack.spacing = 4;stack.translatesAutoresizingMaskIntoConstraints = false;card.contentView.addSubview(stack);NSLayoutConstraint.activate([card.leadingAnchor.constraint(equalTo:contentView.leadingAnchor,constant:5),card.trailingAnchor.constraint(equalTo:contentView.trailingAnchor,constant:-5),card.topAnchor.constraint(equalTo:contentView.topAnchor,constant:5),card.bottomAnchor.constraint(equalTo:contentView.bottomAnchor,constant:-5),stack.leadingAnchor.constraint(equalTo:card.contentView.leadingAnchor,constant:13),stack.trailingAnchor.constraint(equalTo:card.contentView.trailingAnchor,constant:-13),stack.topAnchor.constraint(equalTo:card.contentView.topAnchor,constant:10),stack.bottomAnchor.constraint(equalTo:card.contentView.bottomAnchor,constant:-10)])}
    required init?(coder:NSCoder){fatalError("init(coder:) has not been implemented")}
    func configure(_ chat:ChatRecord){title.text = chat.title;preview.text = chat.messages.last?.content ?? "no messages yet"}
}
