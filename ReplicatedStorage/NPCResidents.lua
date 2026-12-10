-- Ambient characters only: no learner data or player ownership - very basic setup here
return {
 {Id='Mina', Room='Room_04', Wing='ReadingWritingUpperWing', Color=Color3.fromRGB(121,158,143), Skin=Color3.fromRGB(183,128,94), Home=Vector3.new(-75,3,-64),
  Route={Vector3.new(-95,3,-64),Vector3.new(-60,3,-64),Vector3.new(-24,3,-48),Vector3.new(-75,3,-64)},
  Greeting='Hi, I’m Mina! Head downstairs to the Reading & Writing wing for a quiet study spot. Pick a skill in your notebook and settle in!'},
 {Id='Jules', Room='Room_08', Wing='ReadingWritingUpperWing', Color=Color3.fromRGB(159,126,173), Skin=Color3.fromRGB(228,183,142), Home=Vector3.new(0,4,-130),
  Route={Vector3.new(-20,4,-135),Vector3.new(0,4,-145),Vector3.new(20,4,-135),Vector3.new(0,3,-120),Vector3.new(0,4,-130)},
  Greeting='Hey, I’m Jules! Want to study outside? Head downstairs and out to the courtyard. Bring your notebook and try a few practice questions!'},
 {Id='Theo', Room='Room_15', Wing='QuantitativeUpperWing', Color=Color3.fromRGB(194,151,83), Skin=Color3.fromRGB(112,76,56), Home=Vector3.new(75,3,-64),
  Route={Vector3.new(95,3,-64),Vector3.new(60,3,-64),Vector3.new(24,3,-48),Vector3.new(75,3,-64)},
  Greeting='Hi, I’m Theo! Head downstairs to the Math wing to work on a skill. You can also take your notebook to the courtyard for a change of scenery.'},
}

