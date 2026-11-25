name := "flight_prediction"

version := "0.1"

scalaVersion := "2.13.17"

val sparkVersion = "4.1.1"

Compile / mainClass := Some("es.upm.dit.ging.predictor.MakePrediction")

libraryDependencies ++= Seq(
  "org.apache.spark" %% "spark-core" % sparkVersion % "provided",
  "org.apache.spark" %% "spark-sql" % sparkVersion % "provided",
  "org.apache.spark" %% "spark-mllib" % sparkVersion % "provided",
  "org.apache.spark" %% "spark-streaming" % sparkVersion % "provided",
  "org.apache.spark" %% "spark-sql-kafka-0-10" % sparkVersion % "provided",
  "org.mongodb.spark" %% "mongo-spark-connector" % "10.5.0" % "provided"
)
