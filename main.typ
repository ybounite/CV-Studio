
#import "templates/professional.typ": resume

#let filename = sys.inputs.at(
  "cv",
  default: "data/cv.json"
)

#let cv = json(filename)

#resume(cv)