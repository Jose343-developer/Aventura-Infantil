import UIKit
import FirebaseFirestore

class RankingViewController: UIViewController, UITableViewDataSource {

    var tabla: UITableView!
    var listaRankings: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        setupTabla()
        cargarRankingPorTiempo()
    }
    
    func setupTabla() {
        let titulo = UILabel(frame: CGRect(x: 0, y: 20, width: view.frame.width, height: 50))
        titulo.text = "🏆 Los Más Rápidos 🏆" // Título actualizado
        titulo.textAlignment = .center
        titulo.font = .boldSystemFont(ofSize: 24)
        view.addSubview(titulo)
        
        tabla = UITableView(frame: CGRect(x: 0, y: 80, width: view.frame.width, height: view.frame.height - 80))
        tabla.dataSource = self
        tabla.register(UITableViewCell.self, forCellReuseIdentifier: "celda")
        view.addSubview(tabla)
    }
    
    // MARK: - CONSULTA NUEVA (POR TIEMPO)
    func cargarRankingPorTiempo() {
        let db = Firestore.firestore()
        
        // OJO AQUÍ:
        // 1. Ordenamos por "tiempo"
        // 2. descending: false (Porque queremos el MENOR tiempo arriba)
        db.collection("rankings")
            .whereField("juego", isEqualTo: "limpieza_oceano")
            .order(by: "tiempo", descending: false)
            .limit(to: 10)
            .getDocuments { (snapshot, error) in
                
                if let error = error {
                    print("❌ ERROR DE ÍNDICE: \(error.localizedDescription)")
                    // IMPORTANTE: COPIA EL NUEVO LINK DE LA CONSOLA
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self.listaRankings = documents.map { doc in
                    let data = doc.data()
                    let nombre = data["usuario_nombre"] as? String ?? "Anónimo"
                    let tiempo = data["tiempo"] as? Double ?? 0.0
                    
                    // Formato bonito: "Emmanuel: 12.5 seg"
                    return "\(nombre): \(String(format: "%.1f", tiempo)) seg"
                }
                
                self.tabla.reloadData()
            }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listaRankings.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let celda = tableView.dequeueReusableCell(withIdentifier: "celda", for: indexPath)
        // Agregamos medallas a los top 3
        let posicion = indexPath.row + 1
        var medalla = ""
        if posicion == 1 { medalla = "🥇 " }
        else if posicion == 2 { medalla = "🥈 " }
        else if posicion == 3 { medalla = "🥉 " }
        
        celda.textLabel?.text = "\(medalla)#\(posicion) " + listaRankings[indexPath.row]
        return celda
    }
}
