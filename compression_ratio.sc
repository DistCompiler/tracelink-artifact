import scala.util.Using

def calculateRatios(specName: String, variantName: String) =
  val tracesName =
    if variantName == "" then "traces_found" else s"traces_found_$variantName"
  val tracesFolder = os.pwd / "systems" / specName / tracesName
  val tuples =
    os.list(tracesFolder)
      .filter(os.isDir)
      .map: dir =>
        (
          os.size(dir / s"${specName}Validate.tla"),
          os.size(dir / s"${specName}ValOld.tla"),
          os.size(dir / s"${specName}ValidateData.bin")
        )

  (
    tuples.map(_._1.toDouble).sum / tuples.size,
    tuples.map(_._2.toDouble).sum / tuples.size,
    tuples.map(_._3.toDouble).sum / tuples.size
  )

Using.resource(
  com.github.tototoshi.csv.CSVWriter
    .open((os.pwd / "compression_ratio.csv").toIO)
): writer =>
  writer.writeRow(
    Seq("spec", "compressedSize", "naiveSize", "ratio", "binSize")
  )
  for (specName, variantName) <- List(
      ("dqueue", ""),
      ("locksvc", ""),
      ("raftkvs", "1"),
      ("raftkvs", "2"),
      ("raftkvs", "3"),
      ("raftkvs", "3_fail"),
      ("raftkvs", "4"),
      ("raftkvs", "5")
    )
  do
    val (compressedSize, naiveSize, binSize) =
      calculateRatios(specName, variantName)
    writer.writeRow(
      Seq(
        if variantName == "" then specName else s"${specName}_$variantName",
        compressedSize,
        naiveSize,
        compressedSize / naiveSize,
        binSize
      )
    )
  end for
