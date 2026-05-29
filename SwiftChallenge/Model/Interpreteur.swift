//
//  Interpreteur.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 02/04/2023.
//

import Foundation
import ObjectiveC

protocol ScriptCommand {
    func execute(with object:Object) throws -> Object
}

// MARK: Supported commands ----------------------------------------------

//MARK: Operation commands

class Operations : ScriptCommand {
    
    let inputString : String
    
    init(inputString: String) {
        self.inputString = inputString
    }
    
    func execute(with object:Object) throws -> Object {
        
        let expression = NSExpression(format: inputString)
        if let result = expression.expressionValue(with: nil, context: nil) as? NSNumber {
            print("\(result)")
        } else {
            print("Erreur lors de l'évaluation de l'expression.")
        }
        
        return object
    }
}

//MARK: Variable commands

class NewVariable : ScriptCommand {
    
    let variableName : String
    let variableData : Any
    let complexPatern : Bool
    
    init(variableName:String, variableData: Any, complexPatern:Bool) {
        self.variableData = variableData
        self.variableName = variableName
        self.complexPatern = complexPatern
    }
    
    func execute(with object:Object) throws -> Object {
        var newObject = object
        
        if complexPatern {
            
            let expression = NSExpression(format: variableData as! String)
            if let result = expression.expressionValue(with: newObject.variables, context: nil) as? NSNumber {
                newObject.variables[variableName] = result
                return newObject
            }
        } else {
            if let variableDoubleData = Double(variableData as! String) {
                newObject.variables[variableName] = variableDoubleData
                return newObject
            } else {
                newObject.variables[variableName] = variableData
                return newObject
            }
        }

        return object
    }
    
}

//MARK: Class commands

class NewDescription : ScriptCommand {
    
    let description : String
    
    init(description: String) {
        self.description = description
    }
    
    func execute(with object: Object) throws -> Object {
        var newObject = object
        newObject.description = self.description
        return newObject
    }
    
    
}

class NewInfoToShow : ScriptCommand {
    
    var titleDescription : String
    var infoDescription : String
    
    init(titleDescription: String, infoDescription: String) {
        self.titleDescription = titleDescription
        self.infoDescription = infoDescription
    }
    
    func execute(with object: Object) throws -> Object {
        var newObject = object
        
        if let variable = object.variables[String(titleDescription)] {
            titleDescription = variable as! String
        }
        
        if let variable = object.variables[String(infoDescription)] {
            infoDescription = variable as! String
        }
        
        newObject.moreInfo[titleDescription.filter { $0 != "\"" }] = infoDescription.filter { $0 != "\"" }
        return newObject
    }
}

class MoveEntityObject : ScriptCommand {
    
    var xNewPosition : String
    var yNewPosition : String
    var zNewPosition : String
    
    init(xNewPosition: String, yNewPosition: String, zNewPosition: String) {
        self.xNewPosition = xNewPosition
        self.yNewPosition = yNewPosition
        self.zNewPosition = zNewPosition
    }
    
    func execute(with object: Object) throws -> Object {
        let newObject = object
        
        var xPosition : Float = .zero
        var yPosition : Float = .zero
        var zPosition : Float = .zero
        
        if let xVariable = object.variables[String(xNewPosition)] {
            xPosition = Float(xVariable as! String) ?? .zero
        } else {
            xPosition = Float(xNewPosition) ?? .zero
        }
        
        if let yVariable = object.variables[String(yNewPosition)] {
            yPosition = Float(yVariable as! String) ?? .zero
        } else {
            yPosition = Float(yNewPosition) ?? .zero
        }
        
        if let zVariable = object.variables[String(zNewPosition)] {
            zPosition = Float(zVariable as! String) ?? .zero
        } else {
            zPosition = Float(zNewPosition) ?? .zero
        }
        
        let newPosition = SIMD3<Float>(x: xPosition, y: yPosition, z: zPosition)
        newObject.anchorEntity.setPosition(newPosition, relativeTo: object.entity)
        return newObject
    }
}

class PlayAnimation : ScriptCommand {
    
    let animationIndex : Int
    
    init(animationIndex: Int) {
        self.animationIndex = animationIndex
    }
    
    func execute(with object: Object) throws -> Object {
        let newObject = object
        let animationList = object.entity.availableAnimations
        newObject.entity.playAnimation(animationList[animationIndex])
        return newObject
    }
    
    
}



// MARK: Script Analyser --------------------------------------------------

class ScriptParser {
    
    func parse(object:Object) throws -> [ScriptCommand] {
        
        let lines = object.stringCode.split(separator: "\n")
        var commands : [ScriptCommand] = []
        
        if !lines.isEmpty {
            for lineNbr in 0...(lines.count - 1) {
                // On devrait déterminer ici a quelle type de commande avons nous à faire
                if let parseNewVariable = try parseNewVariableCommand(line: lines[lineNbr], indexRow: lineNbr) {
                    commands.append(parseNewVariable)
                } else if let parseNewDescription = try parseChangeDescriptionCommand(line: lines[lineNbr], object: object) {
                    commands.append(parseNewDescription)
                } else if let parseNewInfo = try parseAddMoreInfo(line: lines[lineNbr], object: object) {
                    commands.append(parseNewInfo)
                } else if let parseNewPosition = try parseMoveEntityObject(line: lines[lineNbr], object: object) {
                    commands.append(parseNewPosition)
                } else if let parseNewAnimation = try parsePlayAnimation(line: lines[lineNbr], object: object) {
                    commands.append(parseNewAnimation)
                } else {
                    throw NSError(domain: "Invalid syntax at line \(lineNbr + 1)", code: 0, userInfo: nil)
                }
                
                
            }
        }
        return commands
    }
    
    private func parseNewVariableCommand(line:Substring, indexRow:Int) throws -> NewVariable? {
        
        let lineString = String(line)
        
        let simplePattern = "^var\\s+(\\w+)\\s*=\\s*(\".*\"|\\d+)$"
        let simpleRegex = try NSRegularExpression(pattern: simplePattern)
        
        if let match = simpleRegex.firstMatch(in: lineString, options: [], range: NSRange(location: 0, length: lineString.count)) {
            let nameRange = match.range(at: 1)
            let name = (lineString as NSString).substring(with: nameRange)
            
            let valueRange = match.range(at: 2)
            let variableValue = (lineString as NSString).substring(with: valueRange)
            
            return NewVariable(variableName: name, variableData: variableValue, complexPatern: false)
        }
        
        
        let complexePattern = "^var\\s+(\\w+)\\s*=\\s*(.*)$"
        let complexeRegex = try NSRegularExpression(pattern: complexePattern)
        
        if let match = complexeRegex.firstMatch(in: lineString, options: [], range: NSRange(location: 0, length: lineString.count)) {
            
            let nameRange = match.range(at: 1)
            let name = (lineString as NSString).substring(with: nameRange)
            
            let valueRange = match.range(at: 2)
            let variableValue = (lineString as NSString).substring(with: valueRange)
            
            return NewVariable(variableName: name, variableData: variableValue, complexPatern: true)
        }
        
        
        return nil
    }
    
    
    
    private func parseChangeDescriptionCommand(line:Substring, object:Object) throws -> NewDescription? {
        
        let pattern = "^\(object.name).description\\s*=\\s*\"([^\"]*)\"$"
        let regex = try NSRegularExpression(pattern: pattern)
        let lineString = String(line)
        let matches = regex.matches(in: lineString, options: [], range: NSRange(location:0, length: lineString.count))
        
        if let match = matches.first  { //, match.numberOfRanges == 3
            let stringDescription = (lineString as NSString).substring(with: match.range(at: 1))
            return NewDescription(description: stringDescription)
        }
        
        return nil
        
    }
    
    private func parseAddMoreInfo(line:Substring, object:Object) throws -> NewInfoToShow? {
        
        let pattern = "^\(object.name)\\.showInfo\\(title\\s*:\\s*(\"[^\"]*\"|\\w+)\\s*,\\s*info\\s*:\\s*(\"[^\"]*\"|\\w+)\\)$"
        let regex = try NSRegularExpression(pattern: pattern)
        let lineString = String(line)
        let matches = regex.matches(in: lineString, options: [], range: NSRange(location: 0, length: lineString.count))
        
        if let match = matches.first  {
            let title = (lineString as NSString).substring(with: match.range(at: 1))
            let info = (lineString as NSString).substring(with: match.range(at: 2))
            
            return NewInfoToShow(titleDescription: String(title), infoDescription: String(info))
        }
        
        return nil
        
    }
    
    private func parseMoveEntityObject(line:Substring, object:Object) throws -> MoveEntityObject? {
        
        let pattern = #"^(\#(object.name)).moveTo\(x\s*:\s*(-?\d+|(\w+)),\s*y\s*:\s*(-?\d+|(\w+)),\s*z\s*:\s*(-?\d+|(\w+))\)$"#
        let regex = try NSRegularExpression(pattern: pattern)
        let lineString = String(line)
        let matches = regex.matches(in: lineString, options: [], range: NSRange(location: 0, length: lineString.count))
        
        if let match = matches.first  {
            
            let xNewPosition = (lineString as NSString).substring(with: match.range(at: 2))
            let yNewPosition = (lineString as NSString).substring(with: match.range(at: 4))
            let zNewPosition = (lineString as NSString).substring(with: match.range(at: 6))
            
            return MoveEntityObject(xNewPosition: xNewPosition, yNewPosition: yNewPosition, zNewPosition: zNewPosition)
        }
        
        return nil
        
    }
    
    private func parsePlayAnimation(line:Substring, object:Object) throws -> PlayAnimation? {
        let pattern = #"^(\#(object.name)).playAnimation\(animationNumber\s*:\s*(-?\d+|(\w+))\)$"#
        let regex = try NSRegularExpression(pattern: pattern)
        let lineString = String(line)
        let matches = regex.matches(in: lineString, options: [], range: NSRange(location: 0, length: lineString.count))
        
        if let match = matches.first {
            let animationIndex = (lineString as NSString).substring(with: match.range(at: 2))
            
            return PlayAnimation(animationIndex: Int(animationIndex) ?? 0)
        }
        return nil
    }
    
}

// MARK: Script Interpreter ---------------------------------------------

class ScriptInterpreter {
    
    // Object
    var object : Object
    var parser = ScriptParser()
    
    init(object: Object) {
        self.object = object
    }
    
    func executeScript() throws -> Object {
        
        let commands = try parser.parse(object: object)
        
        for command in commands {
            let newObject = try command.execute(with: object)
            object = newObject
        }
        
        return object
    }
    
    
}
