# --- Paths to your CSV files ---
$X_csv_path = "C:\Users\Amanuel\Documents\digit_classifier\X_1.csv"
$Y_csv_path = "C:\Users\Amanuel\Documents\digit_classifier\Y_1.csv"

# --- Hyperparameters ---
$epochs = 50
$alpha = 0.05
$image_size = 28  # MNIST image size
$flatten_size = $image_size * $image_size

# --- Initialize neuron (784 inputs for MNIST) ---
$neuron = [Neuron]::new($flatten_size)

# --- Read labels from Y.csv (all at once, small memory footprint) ---
$Y_stream = [System.IO.StreamReader]::new($Y_csv_path)
$labels = $Y_stream.ReadLine().Split(",") | ForEach-Object { [double]$_ }
$Y_stream.Close()

# --- Training loop ---
for ($epoch = 1; $epoch -le $epochs; $epoch++) {

    Write-Host "Starting epoch $epoch..."

    $X_stream = [System.IO.StreamReader]::new($X_csv_path)
    $img_index = 0

    while (-not $X_stream.EndOfStream) {

        # --- Read 28 rows (one image) ---
        $img_rows = @()
        for ($r = 0; $r -lt $image_size; $r++) {
            if ($X_stream.EndOfStream) { break }
            $line = $X_stream.ReadLine().Split(",") | ForEach-Object { [double]$_ }
            $img_rows += ,$line
        }

        if ($img_rows.Count -ne $image_size) { break }  # skip incomplete block

        # --- Flatten 28x28 -> 784x1 Matrix ---
        $flat = @()
        foreach ($row in $img_rows) { $flat += $row }
        $X_sample = [Matrix]::new(@($flat), @($flatten_size,1))

        # --- Label as 1x1 Matrix ---
        $y_value = $labels[$img_index]
        $Y_sample = [Matrix]::new(@($y_value), @(1,1))

        # --- Forward propagation ---
        $A_sample = $neuron.forward_prop($X_sample)

        # --- Gradient descent ---
        $neuron.gradient_descent($X_sample, $Y_sample, $A_sample, $alpha)

        $img_index++

        if ($img_index % 1000 -eq 0) {
            Write-Host "Epoch $($epoch): processed $img_index samples..."
        }
    }

    $X_stream.Close()
    Write-Host "Epoch $epoch complete. Total images processed: $img_index"
}

# --- Evaluate on the full dataset after training ---
$X_stream = [System.IO.StreamReader]::new($X_csv_path)
$img_index = 0
$pred_entries = @()

while (-not $X_stream.EndOfStream) {
    $img_rows = @()
    for ($r = 0; $r -lt $image_size; $r++) {
        if ($X_stream.EndOfStream) { break }
        $line = $X_stream.ReadLine().Split(",") | ForEach-Object { [double]$_ }
        $img_rows += ,$line
    }

    if ($img_rows.Count -ne $image_size) { break }

    $flat = @()
    foreach ($row in $img_rows) { $flat += $row }
    $X_sample = [Matrix]::new(@($flat), @($flatten_size,1))

    $A_sample = $neuron.forward_prop($X_sample)

    $pred_entries += if ($A_sample.entries[0] -ge 0.5) {1} else {0}

    $img_index++
}

$X_stream.Close()

# --- Accuracy calculation ---
$true_positive = 0
for ($i=0; $i -lt $labels.Count; $i++) {
    if ($labels[$i] -eq $pred_entries[$i]) { $true_positive++ }
}

$accuracy = $true_positive / $labels.Count