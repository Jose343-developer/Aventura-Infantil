//
//  MiniJuegoViewcontroller.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 25/06/25.
//

import UIKit
import AVFoundation
import FirebaseAuth

struct Animal {
    let nombre: String
    let sonido: String
    let imagen: String
}

class MiniJuegoViewcontroller: UIViewController {

    @IBOutlet weak var imagenAnimal: UIImageView!
    @IBOutlet weak var btnOpcion1: UIButton!
    @IBOutlet weak var btnOpcion2: UIButton!
    @IBOutlet weak var btnOpcion3: UIButton!
    @IBOutlet weak var btnOpcion4: UIButton!
    @IBOutlet weak var btnOpcion5: UIButton!
    
    private var animales: [Animal] = [
        Animal(nombre: "León", sonido: "leon.mp3", imagen: "leon.png"),
        Animal(nombre: "Elefante", sonido: "elefante.mp3", imagen: "yo.png"),
        Animal(nombre: "Jirafa", sonido: "girafa.mp3", imagen: "jirafa.png"),
        Animal(nombre: "Cocodrilo", sonido: "cocodrilo.mp3", imagen: "cocodrilo.png"),
        Animal(nombre: "Cebra", sonido: "zebra.mp3", imagen: "cebra.png")
    ]

    private var animalCorrecto: Animal?
    private var player: AVAudioPlayer?
    private var juegoIniciado = false

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        imagenAnimal.image = nil
        
        // 1. NUEVO: ANTENA PARA ESCUCHAR EL CAMBIO DE COLOR
        NotificationCenter.default.addObserver(self, selector: #selector(aplicarColorFondo), name: NSNotification.Name("ColorCambiado"), object: nil)
    }
    
    // 2. NUEVO: Asegurar que se pinte al entrar
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        aplicarColorFondo()
    }
    
    // AL ENTRAR: Limpiamos todo + Reproducimos Intro + Mostramos Alerta
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !juegoIniciado {
            reproducirIntro()
            mostrarInicioJuego()
            juegoIniciado = true
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        player?.stop() // Callar todo al salir
    }
    
    // 3. NUEVO: Limpieza de memoria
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
    
    // MARK: - Lógica de Audio Intro (Nuclear + Play) ☢️▶️
    private func reproducirIntro() {
        
        // --- VERIFICACIÓN DE MUTE ---
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            print("🤫 Intro silenciada por configuración.")
            return
        }
        // -------------------------------
        
        let nombreIntro = "adivinaelruido.mp3"
        
        guard let path = Bundle.main.path(forResource: nombreIntro, ofType: nil) else {
            print("No se encontró el audio de intro: \(nombreIntro)")
            return
        }
        
        do {
            // 1. NUCLEAR: Cortar audio anterior
            try AVAudioSession.sharedInstance().setActive(false)
            
            // 2. Configurar sesión nueva
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            // 3. Reproducir la intro
            player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            player?.prepareToPlay()
            player?.play()
            
        } catch {
            print("Error audio intro: \(error.localizedDescription)")
        }
    }

    // MARK: - Ventana de Inicio
    private func mostrarInicioJuego() {
        let alerta = UIAlertController(title: "¡Adivina el Sonido!", message: "Escucha el audio y selecciona el animal correcto.", preferredStyle: .alert)
        
        alerta.addAction(UIAlertAction(title: "Comenzar Juego", style: .default) { _ in
            self.iniciarRonda()
        })
        
        alerta.addAction(UIAlertAction(title: "Salir", style: .destructive) { _ in
            self.salirDelJuego()
        })
        
        present(alerta, animated: true)
    }

    // MARK: - Lógica del Juego
    private func iniciarRonda() {
        // Detenemos la intro si sigue sonando
        player?.stop()
        
        imagenAnimal.image = nil
            
        // Escoger animal random
        animalCorrecto = animales.randomElement()

        // Reproducir sonido del animal
        if let sonido = animalCorrecto?.sonido {
            reproducirSonido(nombreArchivo: sonido)
        }

        // Poner nombres en botones
        let botones = [btnOpcion1, btnOpcion2, btnOpcion3, btnOpcion4, btnOpcion5]
        for (index, boton) in botones.enumerated() {
            if index < animales.count {
                boton?.setTitle(animales[index].nombre, for: .normal)
            }
        }
    }

    @IBAction func opcionSeleccionada(_ sender: UIButton) {
        guard let nombreElegido = sender.title(for: .normal),
              let animal = animalCorrecto else { return }

        if nombreElegido == animal.nombre {
            // GANÓ
            imagenAnimal.image = UIImage(named: animal.imagen)
            mostrarResultado(titulo: "✅ ¡Correcto!", mensaje: "¡Era un \(animal.nombre)!")
        } else {
            // PERDIÓ
            mostrarResultado(titulo: "❌ Incorrecto", mensaje: "Ese no era el sonido.")
        }
    }

    // MARK: - Reproducir sonido Genérico
    private func reproducirSonido(nombreArchivo: String) {
        
        // --- VERIFICACIÓN DE MUTE ---
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            print("🤫 Juego silenciado: No se reproduce \(nombreArchivo)")
            return
        }
        // -------------------------------
        
        guard let path = Bundle.main.path(forResource: nombreArchivo, ofType: nil) else { return }

        do {
            player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            player?.prepareToPlay()
            player?.play()
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }

    // MARK: - Alerta Final (Reintentar o Salir)
    private func mostrarResultado(titulo: String, mensaje: String) {
        let alerta = UIAlertController(title: titulo, message: mensaje, preferredStyle: .alert)
        
        alerta.addAction(UIAlertAction(title: "Intentarlo otra vez", style: .default) { _ in
            self.iniciarRonda()
        })
        
        alerta.addAction(UIAlertAction(title: "No, salir", style: .destructive) { _ in
            self.salirDelJuego()
        })
        
        present(alerta, animated: true)
    }
    
    private func salirDelJuego() {
        if let nav = self.navigationController {
            nav.popViewController(animated: true)
        } else {
            self.dismiss(animated: true)
        }
    }
}
