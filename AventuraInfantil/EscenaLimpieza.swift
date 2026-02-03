//
//  EscenaLimpieza.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 06/01/26.
//

import SpriteKit
import FirebaseFirestore
import FirebaseAuth
import AVFoundation

class EscenaLimpieza: SKScene {
    
    // Nodos principales
    var animalNode: SKSpriteNode!
    var basuraNodes: [SKSpriteNode] = []
    var nodoSeleccionado: SKSpriteNode?
    var horaInicio: Date?
    
    // Configuración del juego
    let cantidadBasura = 8
    var basuraRestante = 0
    
    // Timer para generar basura poco a poco
    var timerBasura: Timer?
    
    // MARK: - Variables de Audio
    var player: AVAudioPlayer?      // Para la voz (instrucciones)
    var playerFondo: AVAudioPlayer? // 1. NUEVO: Para la música de fondo
    
    // MARK: - Inicio de la Escena
    override func didMove(to view: SKView) {
        // 1. Activamos gravedad
        physicsWorld.gravity = CGVector(dx: 0, dy: -1.5)
        
        horaInicio = Date()
        
        setupFondoYAnimal()
        iniciarLluviaDeBasura()
        
        // 2. Reproducir Audios (Instrucción + Música de Fondo)
        reproducirIntro()       // La voz
        reproducirMusicaFondo() // La música ambiente
    }
    
    // 3. Si el usuario se sale de la pantalla, cortamos TODO
    override func willMove(from view: SKView) {
        player?.stop()
        playerFondo?.stop() // Cortamos también la música
    }
    
    // MARK: - Lógica de Música de Fondo (Ambiental) 🎵
    func reproducirMusicaFondo() {
        // 1. Verificación de Mute
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            return
        }
        
        let nombreAudio = "musicunderwater.mp3"
        
        guard let path = Bundle.main.path(forResource: nombreAudio, ofType: nil) else {
            print("No se encontró: \(nombreAudio)")
            return
        }
        
        do {
            // No reseteamos la sesión aquí para no cortar la voz de la intro
            playerFondo = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            
            playerFondo?.numberOfLoops = -1 // -1 significa "Loop Infinito"
            playerFondo?.volume = 0.15      // Volumen bajito (15%) para que sea fondo
            playerFondo?.prepareToPlay()
            playerFondo?.play()
            
        } catch {
            print("Error música fondo: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Lógica de Audio Intro (Voz) 🗣️
    func reproducirIntro() {
        
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            print("🤫 Juego Océano silenciado por configuración.")
            return
        }
        
        let nombreAudio = "juego.mp3"
        
        guard let path = Bundle.main.path(forResource: nombreAudio, ofType: nil) else {
            print("No se encontró el audio: \(nombreAudio)")
            return
        }
        
        do {
            // 1. NUCLEAR: Cortar audio anterior (Spotify, etc)
            // Hacemos esto SOLO aquí, para limpiar el canal antes de empezar todo
            try AVAudioSession.sharedInstance().setActive(false)
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            player = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            player?.volume = 1.0 // La voz al 100%
            player?.prepareToPlay()
            player?.play()
            
        } catch {
            print("Error audio intro: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Diseño (Fondo y Animal)
    func setupFondoYAnimal() {
        let fondo = SKSpriteNode(imageNamed: "fondo_marino")
        fondo.position = CGPoint(x: size.width / 2, y: size.height / 2)
        fondo.size = self.size
        fondo.zPosition = -10
        addChild(fondo)
        
        animalNode = SKSpriteNode(imageNamed: "animal_triste")
        animalNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        animalNode.size = CGSize(width: 150, height: 150)
        addChild(animalNode)
    }
    
    // MARK: - Generar Basura (Lluvia)
    func iniciarLluviaDeBasura() {
        basuraRestante = cantidadBasura
        
        let esperar = SKAction.wait(forDuration: 1.5)
        let crear = SKAction.run {
            self.crearUnaBasuraArriba()
        }
        
        let secuencia = SKAction.sequence([crear, esperar])
        run(SKAction.repeat(secuencia, count: cantidadBasura))
    }
    
    func crearUnaBasuraArriba() {
        let basura = SKSpriteNode(imageNamed: "basura")
        basura.name = "basura"
        basura.size = CGSize(width: 90, height: 90)
        
        let randomX = CGFloat.random(in: 50...(size.width-50))
        basura.position = CGPoint(x: randomX, y: size.height + 50)
        
        let radio = max(basura.size.width, basura.size.height) / 2
        basura.physicsBody = SKPhysicsBody(circleOfRadius: radio)
        basura.physicsBody?.isDynamic = true
        basura.physicsBody?.restitution = 0.4
        basura.physicsBody?.linearDamping = 0.8
        basura.physicsBody?.angularDamping = 0.5
        
        addChild(basura)
        basuraNodes.append(basura)
    }
    
    // MARK: - Control Táctil
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let tocado = atPoint(location)
        
        if tocado.name == "basura", let nodo = tocado as? SKSpriteNode {
            nodoSeleccionado = nodo
            nodoSeleccionado?.physicsBody?.affectedByGravity = false
            nodoSeleccionado?.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
        }
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let node = nodoSeleccionado else { return }
        let location = touch.location(in: self)
        node.position = location
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let node = nodoSeleccionado, let body = node.physicsBody else { return }
        
        body.affectedByGravity = true
        
        let location = touch.location(in: self)
        let previousLocation = touch.previousLocation(in: self)
        let dx = location.x - previousLocation.x
        let dy = location.y - previousLocation.y
        
        let fuerza: CGFloat = 20.0
        let impulso = CGVector(dx: dx * fuerza, dy: dy * fuerza)
        body.applyImpulse(impulso)
        
        nodoSeleccionado = nil
    }
    
    // MARK: - Loop del Juego
    override func update(_ currentTime: TimeInterval) {
        
        for (index, basura) in basuraNodes.enumerated().reversed() {
            
            // CASO A: Limpiada (fuera de pantalla por arriba/lados)
            if basura.position.x < -50 || basura.position.x > size.width + 50 || basura.position.y > size.height + 60 {
                
                basura.removeFromParent()
                if index < basuraNodes.count { basuraNodes.remove(at: index) }
                
                basuraRestante -= 1
                print("🗑️ Basura sacada. Quedan: \(basuraRestante)")
                
                if basuraRestante == 0 {
                    ganarJuego()
                }
            }
            // CASO B: Cayó al fondo (Reciclar arriba)
            else if basura.position.y < -50 {
                let randomX = CGFloat.random(in: 50...(size.width-50))
                basura.position = CGPoint(x: randomX, y: size.height + 50)
                basura.physicsBody?.velocity = CGVector(dx: 0, dy: 0)
            }
        }
    }
    
    // MARK: - Victoria
    func ganarJuego() {
        print("¡Ganaste!")
        
        // Detener la música y la voz al ganar
        player?.stop()
        playerFondo?.stop()
        
        physicsWorld.gravity = CGVector(dx: 0, dy: 0)
        
        let label = SKLabelNode(text: "¡HÁBITAT LIMPIO!")
        label.fontSize = 45
        label.fontName = "HelveticaNeue-Bold"
        label.fontColor = .white
        
        let sombra = SKLabelNode(text: "¡HÁBITAT LIMPIO!")
        sombra.fontSize = 45
        sombra.fontName = "HelveticaNeue-Bold"
        sombra.fontColor = .black
        sombra.position = CGPoint(x: 2, y: -2)
        sombra.zPosition = -1
        label.addChild(sombra)
        
        label.position = CGPoint(x: size.width/2, y: size.height/2 + 150)
        label.zPosition = 100
        addChild(label)
        
        animalNode.texture = SKTexture(imageNamed: "animal_feliz")
        
        let escalar = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.2),
            SKAction.scale(to: 1.0, duration: 0.2)
        ])
        let girar = SKAction.rotate(byAngle: .pi * 2, duration: 0.5)
        animalNode.run(SKAction.group([escalar, girar]))
        
        // Guardado de Récord
        guard let user = Auth.auth().currentUser, let horaInicio = horaInicio else { return }
        
        let tiempoTotal = Date().timeIntervalSince(horaInicio)
        
        var nombrePublico = "Jugador"
        if let nombre = user.displayName, !nombre.isEmpty {
            nombrePublico = nombre
        }
        
        let db = Firestore.firestore()
        let ref = db.collection("rankings").document(user.uid)
        
        ref.getDocument { (doc, error) in
            if let doc = doc, doc.exists {
                let tiempoViejo = doc.data()?["tiempo"] as? Double ?? 9999.0
                if tiempoTotal < tiempoViejo {
                    self.guardarEnFirestore(ref: ref, uid: user.uid, nombre: nombrePublico, tiempo: tiempoTotal)
                }
            } else {
                self.guardarEnFirestore(ref: ref, uid: user.uid, nombre: nombrePublico, tiempo: tiempoTotal)
            }
        }
        
        abrirRankingAutomaticamente()
    }
    
    func guardarEnFirestore(ref: DocumentReference, uid: String, nombre: String, tiempo: Double) {
        let datos: [String: Any] = [
            "usuario_id": uid,
            "usuario_nombre": nombre,
            "juego": "limpieza_oceano",
            "tiempo": tiempo,
            "fecha": FieldValue.serverTimestamp()
        ]
        ref.setData(datos)
    }
    
    func abrirRankingAutomaticamente() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            guard let view = self.view, let window = view.window, let rootVC = window.rootViewController else { return }
            var topController = rootVC
            while let presented = topController.presentedViewController {
                topController = presented
            }
            
            let rankingVC = RankingViewController()
            if let sheet = rankingVC.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
            }
            topController.present(rankingVC, animated: true)
        }
    }
}
