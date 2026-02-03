//
//  VideoAnimalViewController.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 25/06/25.
//

import UIKit
import AVKit
import AVFoundation
import FirebaseAuth

class VideoAnimalViewController: UIViewController {

    @IBOutlet weak var btn5: UIButton!
    @IBOutlet weak var btn4: UIButton!
    @IBOutlet weak var btn3: UIButton!
    @IBOutlet weak var btn2: UIButton!
    @IBOutlet weak var btn1: UIButton!
    
    // Variable para reproducir el audio de introducción
    var reproductorIntro: AVAudioPlayer?

    // Lista de nombres de archivos de video
    private let nombresVideos = [
        "vleon.mp4",
        "velefante.mp4",
        "vjirafa.mp4",
        "vcocodrilo.mp4",
        "vcebra.mp4"
    ]

    // MARK: - Configuración de Pantalla (Landscape)
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .landscape
    }

    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        return .landscapeRight
    }

    override var shouldAutorotate: Bool {
        return true
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        // Asignar tags a cada botón
        btn1.tag = 0
        btn2.tag = 1
        btn3.tag = 2
        btn4.tag = 3
        btn5.tag = 4
        
        // 1. NUEVO: ANTENA PARA ESCUCHAR EL CAMBIO DE COLOR AL INSTANTE
        NotificationCenter.default.addObserver(self, selector: #selector(aplicarColorFondo), name: NSNotification.Name("ColorCambiado"), object: nil)
    }
    
    // Esto asegura que se aplique si entras por primera vez
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        aplicarColorFondo()
    }
    
    // Al aparecer la pantalla, cortamos todo y ponemos el audio nuevo
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reproducirAudioIntro()
    }
    
    // Al salir de esta pantalla, callamos el audio
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        reproductorIntro?.stop()
    }
    
    // Limpieza de memoria
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Lógica de Color de Fondo 🎨 (MEJORADA)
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

    // MARK: - Lógica de Audio Intro
    private func reproducirAudioIntro() {
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            print("🤫 La app está en silencio.")
            return // Nos salimos, no reproducimos nada
        }
        
        let nombreAudio = "videos.mp3"
        
        guard let path = Bundle.main.path(forResource: nombreAudio, ofType: nil) else { return }
        
        do {
            // 1. FUERZA BRUTA: Desactivar sesión anterior
            try AVAudioSession.sharedInstance().setActive(false)
            
            // 2. Configurar nueva sesión exclusiva
            try AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)
            try AVAudioSession.sharedInstance().setActive(true)
            
            reproductorIntro = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            reproductorIntro?.prepareToPlay()
            reproductorIntro?.play()
            
        } catch {
            print("Error audio intro: \(error.localizedDescription)")
        }
    }

    // MARK: - Acciones de Botones
    @IBAction func reproducirVideo(_ sender: UIButton) {
        // Si el usuario elige ver un video, callamos la intro
        reproductorIntro?.stop()
        
        let index = sender.tag

        guard index >= 0 && index < nombresVideos.count else {
            print("Índice de botón fuera de rango")
            return
        }

        let nombreArchivo = nombresVideos[index]
        playVideo(named: nombreArchivo)
    }

    private func playVideo(named fileName: String) {
        guard let path = Bundle.main.path(forResource: fileName, ofType: nil) else {
            print("Error: \(fileName) no encontrado")
            return
        }

        let player = AVPlayer(url: URL(fileURLWithPath: path))
        
        // Respetar Mute también en el video
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            player.volume = 0.0
        }

        let playerVC = AVPlayerViewController()
        playerVC.player = player
        playerVC.modalPresentationStyle = .fullScreen

        present(playerVC, animated: true) {
            player.play()
        }
    }
}
