//
//  Object.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 02/04/2023.
//

import SwiftUI
import Combine
import RealityKit
import ARKit


struct Object : Identifiable {
    
    // Identification
    let id : String
    var name : String
    
    // Stocker le visuel de l'objet
    var entity : ModelEntity
    
    // Stocker le point d'ancrage de l'objet
    var anchorEntity : AnchorEntity
    
    // Stocker le code de l'object
    var stringCode : String = ""
    
    // Other info object properties
    var description = ""
    var moreInfo : [String:String] = [:]
    var variables = [String:Any]()
    
    var firstRun : Bool = false
    
    
    
    func test() {
        entity.position = SIMD3<Float>(0,0,0)
    }
    
}
