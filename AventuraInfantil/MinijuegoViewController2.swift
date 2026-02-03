//
//  MinijuegoViewController2.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 06/01/26.
//

//
//  MinijuegoViewController.swift
//  AventuraInfantil
//
//  Created by Emmanuel Rodriguez Flores on 06/01/26.
//

import UIKit
import SpriteKit

class MinijuegoViewController2: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        // 1. Configurar la vista de SpriteKit
        let skView = SKView(frame: view.bounds)
        skView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(skView)
        
        // 2. Cargar nuestra escena
        let escena = EscenaLimpieza(size: view.bounds.size)
        escena.scaleMode = .aspectFill
        skView.presentScene(escena)
        
        // 3. Botón "X" para salir
        let btnSalir = UIButton(frame: CGRect(x: 20, y: 50, width: 40, height: 40))
        btnSalir.setTitle("X", for: .normal)
        btnSalir.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        btnSalir.layer.cornerRadius = 20
        btnSalir.addTarget(self, action: #selector(cerrar), for: .touchUpInside)
        view.addSubview(btnSalir)
    }
    
    @objc func cerrar() {
        dismiss(animated: true)
    }
    
    // Ocultar barra superior (batería, hora) para inmersión
    override var prefersStatusBarHidden: Bool {
        return true
    }
}
