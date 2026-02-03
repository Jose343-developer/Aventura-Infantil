//
//  PerfilViewController.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 06/01/26.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

class PerfilViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    // MARK: - Claves
    let kMuteSound = "app_is_muted"
    // NOTA: Ya no usamos una constante fija para el color, la generamos dinámicamente

    // MARK: - UI Elements
    
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // Tarjeta Principal
    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 25
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.15
        view.layer.shadowOffset = CGSize(width: 0, height: 5)
        view.layer.shadowRadius = 15
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Imagen Perfil
    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "person.crop.circle.fill")
        iv.tintColor = .systemGray4
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = 60
        iv.layer.masksToBounds = true
        iv.layer.borderWidth = 5
        iv.layer.borderColor = UIColor.white.cgColor
        iv.isUserInteractionEnabled = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let editIcon: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "camera.fill"))
        iv.tintColor = .systemOrange // Un toque de color
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Zona de Padres"
        label.font = UIFont.systemFont(ofSize: 24, weight: .heavy)
        label.textAlignment = .center
        label.textColor = .darkGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // --- FORMULARIO (SIEMPRE VISIBLE AHORA) ---
    
    private let editFormStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 15
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let nameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Nombre del Tutor"
        tf.borderStyle = .none
        tf.backgroundColor = UIColor(white: 0.95, alpha: 1)
        tf.layer.cornerRadius = 12
        tf.textAlignment = .center
        tf.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return tf
    }()
    
    private let phoneTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Teléfono de Contacto"
        tf.borderStyle = .none
        tf.backgroundColor = UIColor(white: 0.95, alpha: 1)
        tf.layer.cornerRadius = 12
        tf.keyboardType = .phonePad
        tf.textAlignment = .center
        tf.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return tf
    }()
    
    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Guardar Datos", for: .normal)
        btn.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 0.8, alpha: 1.0) // Azul agradable
        btn.setTitleColor(.white, for: .normal)
        btn.layer.cornerRadius = 12
        btn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        btn.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return btn
    }()
    
    // --- SECCIÓN 2: CONFIGURACIÓN ---
    
    private let dividerLine: UIView = {
        let v = UIView()
        v.backgroundColor = .systemGray5
        v.translatesAutoresizingMaskIntoConstraints = false
        v.heightAnchor.constraint(equalToConstant: 1).isActive = true
        return v
    }()
    
    private let settingsLabel: UILabel = {
        let label = UILabel()
        label.text = "Personalización"
        label.font = UIFont.boldSystemFont(ofSize: 18)
        label.textColor = .gray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Mute
    private let muteLabel: UILabel = {
        let label = UILabel()
        label.text = "Silenciar Música y Efectos"
        label.font = UIFont.systemFont(ofSize: 16)
        return label
    }()
    
    private let muteSwitch: UISwitch = {
        let s = UISwitch()
        s.onTintColor = .systemOrange
        return s
    }()
    
    private let muteStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // Colores
    private let colorLabel: UILabel = {
        let label = UILabel()
        label.text = "Tema de la App"
        label.font = UIFont.systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let colorsStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 15
        stack.distribution = .equalSpacing
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let closeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Cerrar", for: .normal)
        btn.setTitleColor(.systemGray, for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.hidesWhenStopped = true
        ai.color = .white
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    // Firebase
    let db = Firestore.firestore()
    let storage = Storage.storage()
    var imagenSeleccionada: UIImage?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Color de fondo temporal para esta vista (gris clarito para resaltar la tarjeta blanca)
        view.backgroundColor = UIColor(white: 0.92, alpha: 1)
        
        setupLayout()
        setupActions()
        cargarDatosDelUsuario()
        cargarPreferenciasLocales()
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    
    // MARK: - Layout
    private func setupLayout() {
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        contentView.addSubview(cardView)
        contentView.addSubview(profileImageView)
        contentView.addSubview(editIcon)
        contentView.addSubview(activityIndicator)
        
        // Elementos DENTRO de la tarjeta
        cardView.addSubview(titleLabel)
        cardView.addSubview(editFormStack)
        
        // Formulario (Ya sin botón de ocultar)
        editFormStack.addArrangedSubview(nameTextField)
        editFormStack.addArrangedSubview(phoneTextField)
        editFormStack.addArrangedSubview(saveButton)
        
        cardView.addSubview(dividerLine)
        cardView.addSubview(settingsLabel)
        cardView.addSubview(muteStack)
        cardView.addSubview(colorLabel)
        cardView.addSubview(colorsStack)
        cardView.addSubview(closeButton)
        
        muteStack.addArrangedSubview(muteLabel)
        muteStack.addArrangedSubview(muteSwitch)
        
        // --- COLORES ARMÓNICOS CON #ECE0CF ---
        let hexColors = [
            "#ECE0CF", // Tu Principal (Crema)
            "#A9BFA8", // Verde Sabio (Sage) - Muy natural
            "#A3C4D7", // Azul Pastel Suave
            "#E6A57E", // Terracota Suave
            "#FFFFFF"  // Blanco Clásico
        ]
        
        for hex in hexColors {
            let btn = UIButton()
            btn.backgroundColor = hexStringToUIColor(hex: hex)
            btn.layer.cornerRadius = 22 // Circulos de 44px
            btn.layer.borderWidth = 1
            btn.layer.borderColor = UIColor.lightGray.withAlphaComponent(0.5).cgColor
            
            // Sombra pequeña al botón
            btn.layer.shadowColor = UIColor.black.cgColor
            btn.layer.shadowOpacity = 0.1
            btn.layer.shadowOffset = CGSize(width: 0, height: 2)
            btn.layer.shadowRadius = 2
            
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.widthAnchor.constraint(equalToConstant: 44).isActive = true
            btn.heightAnchor.constraint(equalToConstant: 44).isActive = true
            
            btn.addTarget(self, action: #selector(colorTapped(_:)), for: .touchUpInside)
            colorsStack.addArrangedSubview(btn)
        }
        
        NSLayoutConstraint.activate([
            // TARJETA
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 80),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -30),
            
            // FOTO
            profileImageView.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            profileImageView.centerYAnchor.constraint(equalTo: cardView.topAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 120),
            profileImageView.heightAnchor.constraint(equalToConstant: 120),
            
            editIcon.bottomAnchor.constraint(equalTo: profileImageView.bottomAnchor),
            editIcon.trailingAnchor.constraint(equalTo: profileImageView.trailingAnchor),
            editIcon.widthAnchor.constraint(equalToConstant: 35),
            editIcon.heightAnchor.constraint(equalToConstant: 35),
            
            activityIndicator.centerXAnchor.constraint(equalTo: profileImageView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: profileImageView.centerYAnchor),
            
            // TÍTULO
            titleLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            
            // FORMULARIO (Directamente debajo del título)
            editFormStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 25),
            editFormStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 25),
            editFormStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -25),
            
            // DIVISOR
            dividerLine.topAnchor.constraint(equalTo: editFormStack.bottomAnchor, constant: 30),
            dividerLine.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 25),
            dividerLine.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -25),
            
            // CONFIGURACIÓN
            settingsLabel.topAnchor.constraint(equalTo: dividerLine.bottomAnchor, constant: 20),
            settingsLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 25),
            
            muteStack.topAnchor.constraint(equalTo: settingsLabel.bottomAnchor, constant: 20),
            muteStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 25),
            muteStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -25),
            
            colorLabel.topAnchor.constraint(equalTo: muteStack.bottomAnchor, constant: 25),
            colorLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 25),
            
            colorsStack.topAnchor.constraint(equalTo: colorLabel.bottomAnchor, constant: 15),
            colorsStack.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            colorsStack.widthAnchor.constraint(equalTo: cardView.widthAnchor, constant: -50),
            
            closeButton.topAnchor.constraint(equalTo: colorsStack.bottomAnchor, constant: 30),
            closeButton.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            closeButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - Acciones y Helpers
    
    // Helper para convertir HEX a UIColor
    func hexStringToUIColor (hex:String) -> UIColor {
        var cString:String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if (cString.hasPrefix("#")) { cString.remove(at: cString.startIndex) }
        if ((cString.count) != 6) { return UIColor.gray }
        var rgbValue:UInt64 = 0
        Scanner(string: cString).scanHexInt64(&rgbValue)
        return UIColor(
            red: CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: CGFloat(rgbValue & 0x0000FF) / 255.0,
            alpha: CGFloat(1.0)
        )
    }
    
    private func setupActions() {
        saveButton.addTarget(self, action: #selector(guardarCambiosTapped), for: .touchUpInside)
        closeButton.addTarget(self, action: #selector(regresarTapped), for: .touchUpInside)
        muteSwitch.addTarget(self, action: #selector(muteChanged(_:)), for: .valueChanged)
        
        let tapFoto = UITapGestureRecognizer(target: self, action: #selector(seleccionarFoto))
        profileImageView.addGestureRecognizer(tapFoto)
    }
    
    // MARK: - LÓGICA DE USUARIO MULTIPLE (KEYS DINÁMICAS)
    
    // Función auxiliar para obtener la llave única del usuario actual
    func getKeyForColor() -> String {
        guard let uid = Auth.auth().currentUser?.uid else { return "app_background_color_hex_default" }
        return "app_background_color_hex_\(uid)"
    }
    
    @objc func muteChanged(_ sender: UISwitch) {
            // 1. Guardar la preferencia
            UserDefaults.standard.set(sender.isOn, forKey: kMuteSound)
            
            // 2. SI ACTIVASTE EL SILENCIO, CALLAR TODO AHORA MISMO
            if sender.isOn {
                print("🔇 Enviando orden de silencio total...")
                NotificationCenter.default.post(name: NSNotification.Name("StopAudio"), object: nil)
                showAlert("🔇 Sonido Desactivado")
            } else {
                showAlert("🔊 Sonido Activado")
            }
        }
    
    @objc func colorTapped(_ sender: UIButton) {
        guard let color = sender.backgroundColor else { return }
        
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) { sender.transform = .identity }
        }
        
        // Guardar color CON LA LLAVE DEL USUARIO ACTUAL
        if let components = color.cgColor.components {
            let colorArray = components.map { Float($0) }
            let userKey = getKeyForColor() // <--- LLAVE DINÁMICA
            UserDefaults.standard.set(colorArray, forKey: userKey)
            print("💾 Guardado color en: \(userKey)")
        }
        
        NotificationCenter.default.post(name: NSNotification.Name("ColorCambiado"), object: nil)
        showAlert("Tema actualizado 🎨")
    }
    
    func cargarPreferenciasLocales() {
        let isMuted = UserDefaults.standard.bool(forKey: kMuteSound)
        muteSwitch.isOn = isMuted
    }

    // MARK: - Funciones de Foto y Datos (Sin cambios)
    @objc func seleccionarFoto() {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.allowsEditing = true
        picker.sourceType = .photoLibrary
        present(picker, animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let img = info[.editedImage] as? UIImage {
            profileImageView.image = img
            imagenSeleccionada = img
        } else if let img = info[.originalImage] as? UIImage {
            profileImageView.image = img
            imagenSeleccionada = img
        }
        dismiss(animated: true)
    }
    
    @objc func guardarCambiosTapped() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        guard let nombre = nameTextField.text, !nombre.isEmpty else { return }
        
        saveButton.setTitle("Guardando...", for: .normal)
        saveButton.isEnabled = false
        activityIndicator.startAnimating()
        
        if let imagen = imagenSeleccionada, let datosImagen = imagen.jpegData(compressionQuality: 0.5) {
            let ref = storage.reference().child("fotos_perfil/\(uid).jpg")
            ref.putData(datosImagen, metadata: nil) { [weak self] _, error in
                if let error = error {
                    self?.showAlert("Error: \(error.localizedDescription)")
                    self?.restaurarBoton()
                    return
                }
                ref.downloadURL { url, _ in
                    guard let urlStr = url?.absoluteString else { return }
                    self?.actualizarDatos(uid: uid, nombre: nombre, fotoUrl: urlStr)
                }
            }
        } else {
            actualizarDatos(uid: uid, nombre: nombre, fotoUrl: nil)
        }
    }
    
    private func actualizarDatos(uid: String, nombre: String, fotoUrl: String?) {
        var datos: [String: Any] = [
            "nombre": nombre,
            "telefono": phoneTextField.text ?? "",
            "fecha_actualizacion": FieldValue.serverTimestamp()
        ]
        if let url = fotoUrl { datos["foto_url"] = url }
        
        db.collection("usuarios").document(uid).updateData(datos) { [weak self] error in
            self?.restaurarBoton()
            if error == nil {
                self?.showAlert("¡Datos Guardados!")
            }
        }
    }
    
    private func cargarDatosDelUsuario() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        db.collection("usuarios").document(uid).getDocument { [weak self] doc, _ in
            guard let self = self, let data = doc?.data() else { return }
            self.nameTextField.text = data["nombre"] as? String ?? ""
            self.phoneTextField.text = data["telefono"] as? String ?? ""
            if let url = data["foto_url"] as? String {
                self.descargarFoto(url)
            }
        }
    }
    
    private func descargarFoto(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url) {
                DispatchQueue.main.async { self.profileImageView.image = UIImage(data: data) }
            }
        }
    }
    
    private func restaurarBoton() {
        saveButton.setTitle("Guardar Datos", for: .normal)
        saveButton.isEnabled = true
        activityIndicator.stopAnimating()
    }
    
    @objc func regresarTapped() { dismiss(animated: true) }
    @objc func dismissKeyboard() { view.endEditing(true) }
    
    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: "Aviso", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
