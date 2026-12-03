library(tidyverse)

# 1. Set working directory to Downloads (where scp saved your file)
setwd(file.path(Sys.getenv("USERPROFILE"), "Downloads"))

# 2. Import the K=2 admixture matrix from PCAngsd
admix <- as.data.frame(read.table("rice_pcangsd_results.admix.2.Q"))
colnames(admix) <- c("Japonica", "Indica")

# 3. Add sample metadata in the exact row order of rice_bams.txt
samples <- data.frame(
  id = c("Nipponbare (GCA_001433935.1)", "93-11 (GCA_000004655.2)", "Rocca (ERS468346)"),
  subspecies = c("Japonica Reference", "Indica Reference", "Sample (Rocca)")
)

admix <- cbind(samples, admix)

# 4. Reshape to long format for ggplot2
admix_long <- admix %>%
  pivot_longer(
    cols = c("Japonica", "Indica"),
    names_to = "ancestry",
    values_to = "probability"
  )

# Preserve exact sample order on the plot
admix_long$id <- factor(admix_long$id, levels = rev(samples$id))

# 5. Build the structure bar plot
str_plot <- ggplot(admix_long, aes(x = probability, y = id, fill = ancestry)) +
  geom_col(color = "white", linewidth = 0.4, width = 0.7) +
  scale_fill_manual(
    values = c("Japonica" = "#2b5c8f", "Indica" = "#d95f02"),
    name = "Ancestry Component"
  ) +
  scale_x_continuous(expand = c(0, 0), labels = scales::percent_format()) +
  labs(
    title = "Population Structure of Oryza sativa var. Rocca (K = 2)",
    subtitle = "Chromosome 1 (AP014957.1) — 188,104 SNPs via ANGSD & PCAngsd",
    x = "Ancestry Proportion",
    y = NULL
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    legend.position = "top",
    plot.title = element_text(face = "bold"),
    axis.text.y = element_text(face = "bold", color = "black")
  )

# Display and save high-res PNG
print(str_plot)
ggsave("rice_rocca_structure_plot.png", plot = str_plot, width = 8, height = 3.5, dpi = 300)
