//
//  ViewController.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 23/06/25.
//

import UIKit
import FirebaseAuth

class ViewController: UIViewController {
    
    
    @IBOutlet weak var user: UITextField!       // Email
    @IBOutlet weak var pasword: UITextField!    // Contraseña
    @IBOutlet weak var btn1: UIButton!          // Botón "Entrar"
    @IBOutlet weak var btnRegistrarse: UIButton! // "Registrarse"
    

   
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .gray
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        // Gesto para ocultar teclado al tocar fuera
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        
        
        // Si Firebase detecta un usuario guardado Y está verificado, entramos directo.
        if let currentUser = Auth.auth().currentUser {
            // Recargamos el usuario para asegurar que el estatus de verificación esté actualizado
            currentUser.reload { error in
                if currentUser.isEmailVerified {
                    DispatchQueue.main.async {
                        self.performSegue(withIdentifier: "segue2", sender: self)
                    }
                }
            }
        }
    }
    
    // Configuración inicial de la vista
    private func setupUI() {
        view.addSubview(activityIndicator)
        activityIndicator.center = view.center
        
        // Configuración de teclado para evitar errores de tipeo
        user.keyboardType = .emailAddress
        user.autocapitalizationType = .none
        pasword.isSecureTextEntry = true
    }
    
    // MARK: - Actions
    
    // Acción del botón "Entrar" (Login)
    @IBAction func btnaccion(_ sender: UIButton) {
        guard let email = user.text, !email.isEmpty else {
            showAlert(message: "Por favor ingresa el correo electrónico.")
            return
        }
        
        guard let password = pasword.text, !password.isEmpty else {
            showAlert(message: "Por favor ingresa la contraseña.")
            return
        }
        
        loginWithFirebase(email: email, password: password)
    }
    
    // Acción del botón "Registrarse" (Navegación)
    @IBAction func irARegistro(_ sender: UIButton) {
        performSegue(withIdentifier: "segueRegistro", sender: self)
    }
    
 
    
    private func loginWithFirebase(email: String, password: String) {
        showLoading(true)
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            
            // Evitar fugas de memoria
            guard let self = self else { return }
            
            self.showLoading(false)
            
            if let error = error {
                // Manejo de errores
                self.handleLoginError(error)
                return
            }
            
           
            guard let user = authResult?.user else { return }
            
            if user.isEmailVerified {
              
                print("Login exitoso y verificado: \(user.email ?? "")")
                self.performSegue(withIdentifier: "segue2", sender: self)
            } else {
               
                print("Usuario NO verificado. Bloqueando acceso.")
                
                // 1. Cerrar la sesión inmediatamente para que no se quede "adentro"
                try? Auth.auth().signOut()
                
                // 2. Mostrar alerta explicativa
                let alerta = UIAlertController(
                    title: "Verificación Pendiente",
                    message: "Tu correo no ha sido verificado. Por favor revisa tu bandeja de entrada o carpeta de SPAM.",
                    preferredStyle: .alert
                )
                
                // Opción para reenviar el correo si se le perdió
                alerta.addAction(UIAlertAction(title: "Reenviar Correo", style: .default) { _ in
                    user.sendEmailVerification()
                    self.showAlert(message: "Correo de verificación reenviado a \(email)")
                })
                
                alerta.addAction(UIAlertAction(title: "Entendido", style: .cancel))
                
                self.present(alerta, animated: true)
            }
        }
    }
    

    
    private func handleLoginError(_ error: Error) {
        let nsError = error as NSError
        var mensaje = "Error al iniciar sesión."
        
        if let errorCode = AuthErrorCode(rawValue: nsError.code) {
            switch errorCode {
            case .wrongPassword:
                mensaje = "La contraseña es incorrecta."
            case .userNotFound:
                mensaje = "No existe una cuenta con este correo."
            case .invalidEmail:
                mensaje = "El formato del correo es inválido."
            case .userDisabled:
                mensaje = "Esta cuenta ha sido inhabilitada."
            case .networkError:
                mensaje = "Error de conexión. Revisa tu internet."
            default:
                mensaje = error.localizedDescription
            }
        } else {
            mensaje = error.localizedDescription
        }
        
        showAlert(message: mensaje)
    }
    
    // Control visual de la carga
    private func showLoading(_ isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
            btn1.isEnabled = false
            btn1.alpha = 0.5
            btnRegistrarse.isEnabled = false
        } else {
            activityIndicator.stopAnimating()
            btn1.isEnabled = true
            btn1.alpha = 1.0
            btnRegistrarse.isEnabled = true
        }
    }
    
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Aviso", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
   

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            forcePortrait()
        }

        private func forcePortrait() {
            if #available(iOS 16.0, *) {
                let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
                windowScene?.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
            } else {
                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
            }
        }

        override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
            return .portrait
        }

        override var shouldAutorotate: Bool {
            return true
        }
}
