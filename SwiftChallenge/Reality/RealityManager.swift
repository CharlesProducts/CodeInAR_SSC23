//
//  RealityManager.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 01/04/2023.
//

import SwiftUI
import Combine
import RealityKit
import ARKit

enum ARAction {
    case placeObject(objectName:String)
    case removeAllAnchors
    case detectEntity
    case deleteEntity(object:Object)
    case deleteAllEntity
}

class ARManager {
    static let shared = ARManager()
    private init() {}
    
    var actionStream = PassthroughSubject<ARAction, Never>()
    
}

struct ARViewContainer: UIViewRepresentable {
    
    @ObservedObject var customARView : CustomARView
    
    func makeUIView(context: Context) -> CustomARView {
        
        // Config AR session
        let session = customARView.session
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        
        // Add frameSemantics
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            config.frameSemantics.insert(.personSegmentationWithDepth)
        } else {
            print("People occlusion is not supported on this device.")
        }
        
        // Run AR session
        session.run(config)
        
        // Add coaching overlay
        let coachingOverlay = ARCoachingOverlayView()
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        coachingOverlay.session = session
        coachingOverlay.goal = .horizontalPlane
        customARView.addSubview(coachingOverlay)
        
        return customARView
    }
    
    func updateUIView(_ uiView: CustomARView, context: Context) {}
    
}

// ------------------------------------------------------------

class CustomARView: ARView, ObservableObject {
    
    // MARK: Init -------
    required init(frame frameRect: CGRect) {
        super.init(frame: frameRect)
    }
    
    dynamic required init?(coder decoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    convenience init() {
        self.init(frame: UIScreen.main.bounds)
        
        subscribeToActionStream()
        
        // Other action at launch :

    }
    
    func configurationARSession() {
        
        let configuration = ARWorldTrackingConfiguration()
        
        // Add frameSemantics
        configuration.frameSemantics.insert(.personSegmentationWithDepth)
                
        // Run session
        self.session.pause()
        self.session.run(configuration)
        
    }
    
    private var cancellables : Set<AnyCancellable> = []
    func subscribeToActionStream() {
        ARManager.shared.actionStream
            .sink { [weak self] action in
                switch action {
                case .placeObject(let nameObject):
                    if nameObject == "car" {
                        self?.placeCarObject()
                    } else if nameObject == "plane" {
                        self?.placePlaneObject()
                    } else if nameObject == "block" {
                        self?.placeBlock()
                    } else if nameObject == "sphere" {
                        self?.placeSphere()
                    } else {
                        print("ERROR: The wrong element has been called")
                    }
                    
                case .removeAllAnchors:
                    self?.scene.anchors.removeAll()
                    self?.entityList.removeAll()
                
                case .detectEntity:
                    let entity = self?.findAimingObject()
                    self?.searchIndexEntity(with: entity ?? "")
                    
                case .deleteEntity(let object) :
                    self?.deleteEntity(object: object)
                    
                case .deleteAllEntity:
                    self?.deleteAllEntity()

                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: Edit Scene
    
    var ARConfiguration : ARWorldTrackingConfiguration {
        let conf = ARWorldTrackingConfiguration()
        conf.planeDetection = .horizontal
        return conf
    }
    
    // Add Entity
    @Published var entityList : [Object] = []
    @Published var aimingEntity : Int?
    
    // 3D Model
    let carModelEntity = try! ModelEntity.loadModel(named: "toy_car")
    let planeModelEntity = try! ModelEntity.loadModel(named: "toy_biplane_idle")
    
    func placeBlock() {
        let block = MeshResource.generateBox(size: 0.2)
        let material = SimpleMaterial(color: UIColor(.gray), isMetallic: true)
        let entity = ModelEntity(mesh: block, materials: [material])
        let nameEntity = UUID().uuidString
        entity.name = nameEntity
        
        let anchor = AnchorEntity(.plane(.horizontal, classification: .floor, minimumBounds: .one))
        
        // Ajouter le composant CollisionComponent à l'entité du bloc
        let collisionShape = ShapeResource.generateBox(size: [0.2, 0.2, 0.2])
        entity.components[CollisionComponent.self] = CollisionComponent(shapes: [collisionShape], mode: .default, filter: .sensor)
        
        // Create object
        var newObject = Object(id: nameEntity, name: "Block", entity: entity, anchorEntity: anchor)
        
        // Add properties
        let codeObject = "var maker = \"Apple.inc\"\n\n\nBlock.description = \"Simple cube with no history to list. How did he get here ?\"\n\nBlock.showInfo(title:\"Color :\", info:\"Gray\")\n\nBlock.showInfo(title:\"Made by :\", info:maker)"
        newObject.stringCode = codeObject
        
        // Add to object list
        entityList.append(newObject)
        
        anchor.addChild(entity)
        
        scene.addAnchor(anchor)
    }
    
    func placeSphere() {
        let block = MeshResource.generateSphere(radius: 0.1)
        let material = SimpleMaterial(color: UIColor(.gray), isMetallic: true)
        let entity = ModelEntity(mesh: block, materials: [material])
        let nameEntity = UUID().uuidString
        entity.name = nameEntity
        
        let anchor = AnchorEntity(.plane(.horizontal, classification: .floor, minimumBounds: .one))
        
        // Ajouter le composant CollisionComponent à l'entité du bloc
        let collisionShape = ShapeResource.generateBox(size: [0.2, 0.2, 0.2])
        entity.components[CollisionComponent.self] = CollisionComponent(shapes: [collisionShape], mode: .default, filter: .sensor)
        
        // Create object
        var newObject = Object(id: nameEntity, name: "Sphere", entity: entity, anchorEntity: anchor)
        
        // Add properties
        let codeObject = "var maker = \"Apple.inc\"\n\n\nSphere.description = \"Simple cube with no history to list. How did he get here ?\"\n\nSphere.showInfo(title:\"Color :\", info:\"Gray\")\n\nSphere.showInfo(title:\"Made by :\", info:maker)"
        newObject.stringCode = codeObject
        
        // Add to object list
        entityList.append(newObject)
        
        anchor.addChild(entity)
        
        scene.addAnchor(anchor)
    }
    
    func placeCarObject() {
        let carEntity = carModelEntity.clone(recursive: true)
        let nameEntity = UUID().uuidString
        carEntity.name = nameEntity
        
        let anchor = AnchorEntity(.plane(.horizontal, classification: .floor, minimumBounds: .one))
        
        // Edit Object
        carEntity.setScale(SIMD3<Float>(0.02,0.02,0.02), relativeTo: anchor)

        
        // Ajouter le composant CollisionComponent à l'entité du bloc
        carEntity.generateCollisionShapes(recursive: true)
        
        // Create object
        var newObject = Object(id: nameEntity, name: "Car", entity: carEntity, anchorEntity: anchor)
        
        // Add properties
        let codeObject = "var maker = \"Apple.inc\"\n\n\nCar.description = \"Incredible rocket car imagined by aerospace fans who would have liked to have nasa on hand to carry out this project. Maybe you could do it ?\"\n\nCar.showInfo(title:\"Color :\", info:\"Yellow & Red & Metal\")\n\nCar.showInfo(title:\"Made by :\", info:maker)"
        newObject.stringCode = codeObject
        
        // Add to object list
        entityList.append(newObject)
        
        anchor.addChild(carEntity)
        
        scene.addAnchor(anchor)
        
    }
    
    func placePlaneObject() {
        let planeEntity = self.planeModelEntity.clone(recursive: true)
        let nameEntity = UUID().uuidString
        planeEntity.name = nameEntity
        
        let anchor = AnchorEntity(.plane(.horizontal, classification: .floor, minimumBounds: .one))
        
        // Edit Object
        planeEntity.setScale(SIMD3<Float>(0.02,0.02,0.02), relativeTo: anchor)
        
        // Ajouter le composant CollisionComponent à l'entité du bloc
        planeEntity.generateCollisionShapes(recursive: true)
        
        // Create object
        var newObject = Object(id: nameEntity, name: "Plane", entity: planeEntity, anchorEntity: anchor)
        
        // Add properties
        let codeObject = "var maker = \"Apple.inc\"\n\nvar animationNbr = 1\n\n\nPlane.description = \"Incredible collector\'s plane a little rusty with engine still functional. It\'s just waiting for you to run the engine!\"\n\nPlane.showInfo(title:\"Color :\", info:\"Yellow & Green\")\n\nPlane.showInfo(title:\"Made by :\", info:maker)\n\nPlane.playAnimation(animationNumber: animationNbr)"
        newObject.stringCode = codeObject
        
        // Add to object list
        entityList.append(newObject)
        
        anchor.addChild(planeEntity)
        
        scene.addAnchor(anchor)
    }
    
    // Search entity
    func searchIndexEntity(with id:String) {
        guard let index = entityList.firstIndex(where:{$0.id == id}) else {
            print("No entity with this ID")
            return
        }
        
        self.aimingEntity = index
        
    }
    
    // Remove entity
    func deleteEntity(object: Object) {
        
        // Delete entity in the scene
        object.entity.removeFromParent()
        
        // Delete object frome object list
        if let objectIndex = self.entityList.firstIndex(where: {$0.id == object.id}) {
            self.entityList.remove(at: objectIndex)
        }
        
    }
    
    func deleteAllEntity() {
        self.scene.anchors.removeAll()
        self.entityList.removeAll()
    }
    
    // Change color object
    func changeObjectColor(entity:ModelEntity?, with color:Color) {
        
        guard let entity = entity else {
            print("Nul")
            return
        }
        
        let newMaterial = SimpleMaterial(color: UIColor(color), isMetallic: true)
        entity.model?.materials = [newMaterial]
    }

}



extension ARView {
    
    func findAimingObject() -> String? {
        
        let screenCenter = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2)
        
        guard let result = self.entity(at: screenCenter) else {
            print("No object has been detected !")
            return nil
        }
        
        print("Entity found : \(result.name)")
        
        return result.name
    }
    
    
}
