//
//  GpsViewcontroller.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 26/06/25.
//

import UIKit
import MapKit
import AVFoundation
import UIKit
import AVFoundation
import FirebaseAuth 

class GpsViewcontroller: UIViewController {

    @IBOutlet weak var btn1: UIButton!
    @IBOutlet weak var btn2: UIButton!
    @IBOutlet weak var btn3: UIButton!
    @IBOutlet weak var btn4: UIButton!
    @IBOutlet weak var btn5: UIButton!
    @IBOutlet weak var mapView: MKMapView!
    
    // Variable para el reproductor de audio
    var reproductorGPS: AVAudioPlayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Establecer una ubicación inicial
        let ubicacionInicial = CLLocationCoordinate2D(latitude: 0.0, longitude: 0.0)
        moverMapaA(coordenada: ubicacionInicial, titulo: "Mundo Animal")
    }
    
    // 1. NUEVO: Pintar fondo cada vez que entra
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        aplicarColorFondo()
    }
    
    // Al aparecer, cortamos audios anteriores y reproducimos la explicación
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reproducirAudioUbicaciones()
    }
    
    // Al salir, silenciamos el audio
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        reproductorGPS?.stop()
    }
    
    // MARK: - Lógica de Color de Fondo 🎨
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
    
    // MARK: - Lógica de Audio Blindada
    private func reproducirAudioUbicaciones() {
        // Checar si está en Mute
        if UserDefaults.standard.bool(forKey: "app_is_muted") {
            print("🤫 La app está en silencio.")
            return
        }
        
        let nombreAudio = "ubicaciones-animles.mp3"
        
        guard let path = Bundle.main.path(forResource: nombreAudio, ofType: nil) else {
            print("Error: No se encontró el archivo \(nombreAudio)")
            return
        }
        
        do {
            // 1. FUERZA BRUTA: Cortar audio anterior
            try AVAudioSession.sharedInstance().setActive(false)
            
            // 2. Nueva sesión
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            reproductorGPS = try AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
            reproductorGPS?.prepareToPlay()
            reproductorGPS?.play()
            print("Reproduciendo GPS y silenciando a Aventurín.")
            
        } catch {
            print("Error al reproducir audio GPS: \(error.localizedDescription)")
        }
    }

    // MARK: - Funciones del Mapa
    func moverMapaA(coordenada: CLLocationCoordinate2D, titulo: String) {
        let region = MKCoordinateRegion(center: coordenada, latitudinalMeters: 10000, longitudinalMeters: 10000)
        mapView.setRegion(region, animated: true)

        // Eliminar pines anteriores
        mapView.removeAnnotations(mapView.annotations)

        // Agregar nuevo pin
        let anotacion = MKPointAnnotation()
        anotacion.coordinate = coordenada
        anotacion.title = titulo
        mapView.addAnnotation(anotacion)
    }

    // MARK: - Acciones de Botones
    @IBAction func tocarLeon(_ sender: UIButton) {
        let coordenada = CLLocationCoordinate2D(latitude: -1.2921, longitude: 36.8219) // Nairobi
        moverMapaA(coordenada: coordenada, titulo: "León")
    }

    @IBAction func tocarElefante(_ sender: UIButton) {
        let coordenada = CLLocationCoordinate2D(latitude: -18.8792, longitude: 47.5079) // Madagascar
        moverMapaA(coordenada: coordenada, titulo: "Elefante")
    }

    @IBAction func tocarJirafa(_ sender: UIButton) {
        let coordenada = CLLocationCoordinate2D(latitude: -3.3869, longitude: 36.6829) // Serengeti
        moverMapaA(coordenada: coordenada, titulo: "Jirafa")
    }

    @IBAction func tocarCocodrilo(_ sender: UIButton) {
        let coordenada = CLLocationCoordinate2D(latitude: -13.1631, longitude: -72.5450) // Amazonas
        moverMapaA(coordenada: coordenada, titulo: "Cocodrilo")
    }

    @IBAction func tocarCebra(_ sender: UIButton) {
        let coordenada = CLLocationCoordinate2D(latitude: -24.3456, longitude: 31.1234) // Kruger Park
        moverMapaA(coordenada: coordenada, titulo: "Cebra")
    }
    
    // MARK: - Orientación
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .landscape
    }
}
