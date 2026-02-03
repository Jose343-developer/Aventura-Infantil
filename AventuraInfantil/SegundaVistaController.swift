//
//  SegundaVistaController.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 23/06/25.
//

import UIKit
import AVKit
import AVFoundation
import FirebaseAuth
import QuickLook

class SegundaVistaController: UIViewController, QLPreviewControllerDataSource {
    
    @IBOutlet weak var btnLeon: UIButton!
    @IBOutlet weak var btnElefante: UIButton!
    @IBOutlet weak var btnJirafa: UIButton!
    @IBOutlet weak var btnCocodrilo: UIButton!
    @IBOutlet weak var btnCebra: UIButton!
    
    @IBOutlet weak var btnAventurin: UIButton!
    
    private var player: AVAudioPlayer?
    private var animalSeleccionado: Animal?
    
    static var yaSaludoPorPrimeraVez = false
    
    private let animales: [Animal] = [
        Animal(nombre: "León", descripcion: "El rey de la selva. Su rugido puede escucharse a 8 km de distancia.", sonido: "leon.mp3", imagen: "leo.png", audioDescripcion: "desc_leon.mp3"),
        Animal(nombre: "Elefante", descripcion: "El mamífero terrestre más grande. Usa su trompa para casi todo.", sonido: "elefante.mp3", imagen: "elefante_icon", audioDescripcion: "desc_elefante.mp3"),
        Animal(nombre: "Jirafa", descripcion: "El animal más alto del mundo. Duerme solo 2 horas por día.", sonido: "girafa.mp3", imagen: "jirafa_icon", audioDescripcion: "desc_jirafa.mp3"),
        Animal(nombre: "Cocodrilo", descripcion: "Tiene una de las mordidas más poderosas del reino animal.", sonido: "cocodrilo.mp3", imagen: "cocodrilo_icon", audioDescripcion: "desc_cocodrilo.mp3"),
        Animal(nombre: "Cebra", descripcion: "Sus rayas son únicas como huellas dactilares humanas.", sonido: "zebra.mp3", imagen: "cebra_icon", audioDescripcion: "desc_cebra.mp3")
    ]
    
    struct Animal {
        let nombre: String; let descripcion: String; let sonido: String; let imagen: String; let audioDescripcion: String
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
            super.viewDidLoad()
            configurarBotones()
            self.navigationItem.setHidesBackButton(true, animated: true)
            
            // Antena para el Color
            NotificationCenter.default.addObserver(self, selector: #selector(aplicarColorFondo), name: NSNotification.Name("ColorCambiado"), object: nil)
            
            // --- NUEVO: ANTENA PARA CALLAR EL AUDIO ---
            NotificationCenter.default.addObserver(self, selector: #selector(detenerAudioForzado), name: NSNotification.Name("StopAudio"), object: nil)
        }
    
    // Esto sirve por si entras desde otra pantalla que no sea el perfil
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        aplicarColorFondo()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !SegundaVistaController.yaSaludoPorPrimeraVez {
            print("🤖 Aventurín: Hola por primera vez")
            gestionarAudioAventurin()
            SegundaVistaController.yaSaludoPorPrimeraVez = true
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let player = player, player.isPlaying {
            player.stop()
        }
    }
    
    // IMPORTANTE: Eliminar la antena cuando esta pantalla muera para no saturar memoria
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Lógica de Color de Fondo 🎨
    // 2. NUEVO: Agregamos @objc para que NotificationCenter pueda llamarla
    @objc func aplicarColorFondo() {
            // --- LÓGICA DINÁMICA DE USUARIO ---
            var kAppColor = "app_background_color_hex_default"
            if let uid = Auth.auth().currentUser?.uid {
                kAppColor = "app_background_color_hex_\(uid)"
            }
            // ----------------------------------
            
            let guardado = UserDefaults.standard.array(forKey: kAppColor)
            
            if let colorArray = guardado as? [NSNumber] {
                if colorArray.count >= 3 {
                    let r = CGFloat(colorArray[0].floatValue)
                    let g = CGFloat(colorArray[1].floatValue)
                    let b = CGFloat(colorArray[2].floatValue)
                    self.view.backgroundColor = UIColor(red: r, green: g, blue: b, alpha: 1.0)
                } else if colorArray.count >= 1 {
                    let white = CGFloat(colorArray[0].floatValue)
                    self.view.backgroundColor = UIColor(white: white, alpha: 1.0)
                }
            } else {
                self.view.backgroundColor = .systemBackground
            }
        }
    
    private func configurarBotones() {
        let botones = [btnLeon, btnElefante, btnJirafa, btnCocodrilo, btnCebra]
        for (index, boton) in botones.enumerated() {
            let animal = animales[index]
            boton?.setImage(UIImage(named: animal.imagen), for: .normal)
            boton?.imageView?.contentMode = .scaleAspectFit
            boton?.tag = index
        }
    }
    
    // MARK: - Aventurín
    @IBAction func aventurinTapped(_ sender: UIButton) {
        gestionarAudioAventurin()
    }
    
    private func gestionarAudioAventurin() {
        let audioAventurin = "aventurin_hola.mp3"
        
        if let player = player, player.isPlaying {
            player.stop()
            player.currentTime = 0
        }
        reproducirSonido(nombreArchivo: audioAventurin)
    }
    
    // MARK: - Acción Animales
    @IBAction func animalPresionado(_ sender: UIButton) {
        player?.stop()
        
        let animal = animales[sender.tag]
        animalSeleccionado = animal
        
        reproducirSonido(nombreArchivo: animal.audioDescripcion)
        
        let alerta = UIAlertController(title: "🐾 \(animal.nombre)", message: animal.descripcion, preferredStyle: .alert)
        
        alerta.addAction(UIAlertAction(title: "Cerrar", style: .cancel) { _ in
            self.player?.stop()
        })
        
        alerta.addAction(UIAlertAction(title: "Escuchar Ruido", style: .default) { _ in
            self.reproducirSonido(nombreArchivo: animal.sonido)
        })
        
        alerta.addAction(UIAlertAction(title: "Ver en tu Cuarto (AR)", style: .default) { _ in
            self.abrirRealidadAumentada()
        })
        
        present(alerta, animated: true)
    }
    
    // MARK: - Reproductor Inteligente
    private func reproducirSonido(nombreArchivo: String) {
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            print("🤫 Silencio activado: No se reproduce \(nombreArchivo)")
            return
        }
        
        guard let path = Bundle.main.path(forResource: nombreArchivo, ofType: nil) else {
            print("No se encontró el archivo: \(nombreArchivo)")
            return
        }
        do {
            player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            player?.prepareToPlay()
            player?.play()
        } catch {
            print("Error audio: \(error.localizedDescription)")
        }
    }
    
    // MARK: - AR y Navegación
    func abrirRealidadAumentada() {
        let previewController = QLPreviewController()
        previewController.dataSource = self
        present(previewController, animated: true, completion: nil)
    }
    
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int { return 1 }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        guard let path = Bundle.main.path(forResource: "elefante", ofType: "usdz") else {
            fatalError("No se encontró el archivo elefante.usdz")
        }
        return URL(fileURLWithPath: path) as QLPreviewItem
    }
    
    @IBAction func cerrarSesionTapped(_ sender: UIButton) {
        let alerta = UIAlertController(title: "¿Salir?", message: "Se cerrará sesión.", preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Sí, salir", style: .destructive) { _ in
            self.ejecutarCierre()
        })
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alerta, animated: true)
    }
    
    private func ejecutarCierre() {
        do {
            SegundaVistaController.yaSaludoPorPrimeraVez = false
            try Auth.auth().signOut()
            if let nav = self.navigationController {
                nav.popToRootViewController(animated: true)
            } else {
                self.dismiss(animated: true)
            }
        } catch {}
    }
    // --- NUEVO: Función que se ejecuta cuando el padre pone MUTE ---
        @objc func detenerAudioForzado() {
            if let player = player, player.isPlaying {
                player.stop()
                print("🛑 Audio detenido por orden del perfil de padres.")
            }
        }
    
    @IBAction func abrirPerfilTapped(_ sender: UIButton) {
        let n1 = Int.random(in: 1...5); let n2 = Int.random(in: 1...5)
        let alert = UIAlertController(title: "Padres", message: "¿\(n1) + \(n2)?", preferredStyle: .alert)
        alert.addTextField { tf in tf.keyboardType = .numberPad }
        alert.addAction(UIAlertAction(title: "Entrar", style: .default) { _ in
            if let t = alert.textFields?.first?.text, Int(t) == n1 + n2 {
                let vc = PerfilViewController()
                if let sheet = vc.sheetPresentationController { sheet.detents = [.large()] }
                self.present(vc, animated: true)
            }
        })
        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alert, animated: true)
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { return .portrait }
}
