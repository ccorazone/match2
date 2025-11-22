//
//  ViewController.swift
//  match2
//
//  Created by Мади Темешев on 19.11.2025.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var stepsLabel: UILabel!
    
    @IBOutlet weak var timeLabel: UILabel!
    
    @IBOutlet weak var bestStepsLabel: UILabel!
    
    @IBOutlet weak var bestTimeeLabel: UILabel!
    
    var images = ["luffy", "zoro", "aokiji", "brook", "chopper", "ace", "roger", "shanks", "luffy", "zoro", "aokiji", "brook", "chopper", "ace", "roger", "shanks" ]
    var state = Array(repeating: 0, count: 16)
    var isActive = false
    var lastIndex: Int? = nil
    var steps = 0
    var timer: Timer?
    var seconds = 0
    
    var bestTime: Int?
    var bestSteps: Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        images.shuffle()
        loadBest()
        updateBestLabels()
//        timer = Timer.scheduledTimer(withTimeInterval: 1 , repeats: true) { _ in
//            self.seconds += 1
//        }
//        timeLabel.text = "Time: \(seconds)"

        // Do any additional setup after loading the view.
        
    }

    @IBAction func game(_ sender:  UIButton) {
        print(sender.tag)
        if timer == nil{
            timer = Timer.scheduledTimer(withTimeInterval: 1 , repeats: true) { _ in
                self.seconds += 1
                self.timeLabel.text = "Time: \(self.timeToString(self.seconds))"
            }
            
        }
        
        if state[sender.tag - 1] != 0 || isActive{
            return
        }
        sender.setBackgroundImage(UIImage(named: images[sender.tag - 1]), for: .normal)
        sender.backgroundColor = .white
        if lastIndex == nil{
            lastIndex = sender.tag - 1
            state[lastIndex!] = 1

        }else{
            isActive = true
            state[sender.tag - 1] = 1
            steps += 1

            if images[sender.tag - 1] == images[lastIndex!] {
                state[sender.tag - 1] = 2
                state[lastIndex!] = 2
                isActive = false
                lastIndex = nil
            }else{
                Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(clear), userInfo: nil, repeats: false)
            }
            
        }
        stepsLabel.text = "Steps: \(steps)"
        
        
        if checkWin(){
            timer?.invalidate()
            let result = updateScore()
            showAlert(result.newBestTime, result.newBestSteps)
            updateBestLabels()
            timer = nil
            
        }
        
        
        
    }
    func checkWin() -> Bool{
        if !state.contains(0) && !state.contains(1){
                return true
        }
        return false
    }
    func showAlert(_ newBestTime: Bool, _ newBestSteps: Bool){
        var message = "You Win in \(steps) steps and \(timeToString(seconds))"

        if newBestTime || newBestSteps{
            message += "\nNew record!\n"
            if newBestTime{
                message += "Best time: \(timeToString(seconds))\n"
            }
            if newBestSteps{
                message += "Best steps: \(steps)\n"
            }
        }
        let alert = UIAlertController(title: "You Win", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Play Again", style: .default, handler: { UIAlertAction in
            self.clearAll()
        }))
        present(alert, animated: true)
    }
    func timeToString(_ time: Int) -> String{
        let hours = time / 3600
        let minutes = (time % 3600) / 60
        let seconds = time % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    @objc func clear(){
        for i in 0..<16{
            
            if state[i] == 1{
                state[i] = 0
                let button = view.viewWithTag(i + 1) as! UIButton
                button.setBackgroundImage(nil, for: .normal)
                button.backgroundColor = UIColor.systemPurple
               
            }
        }
        lastIndex = nil
        isActive = false
    }
    func updateScore() -> (newBestTime: Bool, newBestSteps: Bool){
        var newBestTime = false
        var newBestSteps = false
        if bestTime == nil || seconds < bestTime!{
            bestTime = seconds
            newBestTime = true
            UserDefaults.standard.set(bestTime, forKey: "bestTime")
        }
        if bestSteps == nil || steps < bestSteps!{
            bestSteps = steps
            UserDefaults.standard.set(bestSteps, forKey: "bestSteps")
            newBestSteps = true
        }
        return (newBestTime, newBestSteps)
    }
    func loadBest(){
        bestSteps = UserDefaults.standard.object(forKey: "bestSteps") as? Int
        bestTime = UserDefaults.standard.object(forKey: "bestTime") as? Int
    }
    func updateBestLabels(){
        if let bestTime = bestTime{
            bestTimeeLabel.text = "Best Time: \(timeToString(bestTime))"
        }else{
            bestTimeeLabel.text = "Best Time: -"
        }
        
        if let bestSteps = bestSteps{
            bestStepsLabel.text = "Best Steps: \(bestSteps)"
        }else{
            bestStepsLabel.text = "Best Steps: -"
        }
    }
    
    func clearAll(){
        for i in 0..<16{
            state[i] = 0
            let button = view.viewWithTag(i + 1) as! UIButton
            button.setBackgroundImage(nil, for: .normal)
            button.backgroundColor = UIColor.systemPurple
        }
        isActive = false
        lastIndex = nil
        seconds = 0
        timer = nil
        steps = 0
        images.shuffle()
        stepsLabel.text = "Steps: 0"
        timeLabel.text = "Time: 00:00:00"
    }
    
}

