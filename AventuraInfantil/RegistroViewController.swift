//
//  RegistroViewController.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 24/06/25.
//

import UIKit
import FirebaseAuth
import FirebaseFirestore

class RegistroViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var registrarBtn: UIButton!
    
    // Indicador de carga
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .gray
        indicator.hidesWhenStopped = true
        return indicator
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        // Ocultar teclado al tocar fuera
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    
    private func setupUI() {
        view.addSubview(activityIndicator)
        activityIndicator.center = view.center
        
        emailTextField.keyboardType = .emailAddress
        emailTextField.autocapitalizationType = .none
        passwordTextField.isSecureTextEntry = true
        
        // Configuración visual para el campo nombre
        nameTextField.autocapitalizationType = .words
    }

    // MARK: - Actions
    @IBAction func registrarTapped(_ sender: UIButton) {
        // Validaciones
        guard let nombre = nameTextField.text, !nombre.isEmpty else {
            showAlert(message: "Por favor escribe tu nombre.")
            return
        }
        
        guard let email = emailTextField.text, !email.isEmpty else {
            showAlert(message: "Escribe un correo electrónico.")
            return
        }
        
        guard let password = passwordTextField.text, !password.isEmpty else {
            showAlert(message: "Escribe una contraseña.")
            return
        }
        
        if password.count < 6 {
            showAlert(message: "La contraseña debe tener al menos 6 caracteres.")
            return
        }

        crearUsuarioFirebase(nombre: nombre, email: email, password: password)
    }
    
    private func crearUsuarioFirebase(nombre: String, email: String, password: String) {
        showLoading(true)
        
        // 1. Crear usuario en Auth
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            
            if let error = error {
                self.showLoading(false)
                self.handleFirebaseError(error)
                return
            }
            
            // Si llegamos aquí, el usuario se creó en Auth.
            guard let userId = authResult?.user.uid else { return }
            
            // Actualizar el "DisplayName" en Auth para que no salga nil luego
            let changeRequest = authResult?.user.createProfileChangeRequest()
            changeRequest?.displayName = nombre
            changeRequest?.commitChanges(completion: nil)
            
            self.guardarDatosEnFirestore(userId: userId, nombre: nombre, email: email)
        }
    }
    
    // MARK: - Guardado y Verificación (MODIFICADO AQUÍ) ⚠️
    private func guardarDatosEnFirestore(userId: String, nombre: String, email: String) {
        let db = Firestore.firestore()
        
        let datosUsuario: [String: Any] = [
            "nombre": nombre,
            "email": email,
            "fecha_creacion": FieldValue.serverTimestamp(),
            "rol": "padre"
        ]
        
        // Guardamos en Firestore
        db.collection("usuarios").document(userId).setData(datosUsuario) { [weak self] error in
            guard let self = self else { return }
            self.showLoading(false)
            
            if let error = error {
                print("Error guardando datos: \(error)")
                self.showAlert(message: "Usuario creado, pero hubo un error guardando el perfil.")
            } else {
                print("¡Datos guardados!")
                
                // --- AQUÍ EMPIEZA LA MAGIA DE LA VERIFICACIÓN ---
                
                // 1. Enviar correo de verificación
                Auth.auth().currentUser?.sendEmailVerification { error in
                    if let error = error {
                        print("Error enviando correo: \(error.localizedDescription)")
                        self.showAlert(message: "Cuenta creada, pero no pudimos enviar el correo de verificación.")
                    } else {
                        // 2. Mostrar Alerta explicativa
                        let alerta = UIAlertController(
                            title: "¡Casi listo!",
                            message: "Hemos enviado un correo a \(email). Por favor, revisa tu bandeja de entrada (y la carpeta de SPAM) y haz clic en el enlace para activar tu cuenta.",
                            preferredStyle: .alert
                        )
                        
                        alerta.addAction(UIAlertAction(title: "Entendido, ir al Login", style: .default) { _ in
                            // 3. Cerrar sesión técnica (para que no entre sin verificar)
                            try? Auth.auth().signOut()
                            
                            // 4. Regresar a la pantalla de Login
                            // Si estás en un NavigationController usa esto:
                            self.navigationController?.popToRootViewController(animated: true)
                            // Si presentaste la pantalla modalmente, usa esto:
                            self.dismiss(animated: true, completion: nil)
                        })
                        
                        self.present(alerta, animated: true)
                    }
                }
                // --- FIN DE LA MAGIA ---
            }
        }
    }
    
    // MARK: - Helpers
    private func handleFirebaseError(_ error: Error) {
        let nsError = error as NSError
        var mensaje = "Error al registrarse."
        
        if let errorCode = AuthErrorCode(rawValue: nsError.code) {
            switch errorCode {
            case .emailAlreadyInUse:
                mensaje = "Este correo ya está en uso."
            case .invalidEmail:
                mensaje = "Correo inválido."
            case .weakPassword:
                mensaje = "Contraseña débil (mínimo 6 caracteres)."
            case .networkError:
                mensaje = "Error de conexión."
            default:
                mensaje = error.localizedDescription
            }
        } else {
            mensaje = error.localizedDescription
        }
        
        showAlert(message: mensaje)
    }

    private func showLoading(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
            registrarBtn.isEnabled = false
            registrarBtn.alpha = 0.5
        } else {
            activityIndicator.stopAnimating()
            registrarBtn.isEnabled = true
            registrarBtn.alpha = 1.0
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Atención", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}
