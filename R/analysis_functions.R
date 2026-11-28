#' Summarize a numeric variable
#'
#' @param x A numeric vector.
#' @return A data frame of descriptive statistics.
#' @export
#'
#' @examples
#' numeric_summary(c(1, 2, 3, 4, NA))

numeric_summary <- function(x) {
  
  n <- sum(!is.na(x))
  missing <- sum(is.na(x))
  
  result <- data.frame(
    n = n,
    missing = missing,
    mean = mean(x, na.rm = TRUE),
    sd = stats::sd(x, na.rm = TRUE),
    median = stats::median(x, na.rm = TRUE),
    IQR = stats::IQR(x, na.rm = TRUE)
  )
  
  if (n > 0) {
    result$min <- min(x, na.rm = TRUE)
    result$max <- max(x, na.rm = TRUE)
  } else {
    result$min <- NA_real_
    result$max <- NA_real_
  }
  
  return(result)
}
