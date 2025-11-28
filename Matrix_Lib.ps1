class Matrix
{
    ## Method to store the numbers in the matrix
    [double[]] $entries;

    ## Dimensions of the matrix
    [int[]] $order;

    ## Constructor function
    Matrix([double[]] $entries, [int[]] $order)
    {
        ## Check if the matrix is 2 dimensional
        if ($order.Count -gt 2)
        {
            throw "Invalid order";
        }
        
        ## Check if entries number and dimensions match
        if ($order[0] * $order[1] -ne $entries.Count)
        {
            throw "Entry length and order do not match";
        }

        ## Storing the data
        $this.entries = $entries;
        $this.order = $order;
    }

    ## Get the "r"th row of the matrix
    [Matrix] row([int] $r)
    {
        if ($r -ge $this.order[0])
        {
            throw "Index out of bounds";
        }
        [int] $start = $r * $this.order[1];
        return New-Object Matrix($($this.entries[$start..$($start + $this.order[1] - 1)]), @(1, $this.order[1]));
    }

    ## Get the "c"th column of the matrix
    [Matrix] col([int] $c)
    {
        if ($c -ge $this.order[1])
        {
            throw "Index out of bounds";
        }
        [int] $i = 0;
        [double[]] $col_entries = New-Object double[]($this.order[0]);
        while ($i -lt $this.order[0])
        {
            $col_entries[$i] = $this.entries[$i * $this.order[1] + $c]
            $i += 1;
        }
        return New-Object Matrix($col_entries, @($this.order[0], 1));
    }

    ## Transpose
    [Matrix] T()
    {
        [Matrix] $transpose = New-Object Matrix($(New-Object double[]($this.entries.Count)), @($this.order[1], $this.order[0]));
        [int] $i = 0;
        while ($i -lt $transpose.order[0])
        {
            [int] $j = 0;
            while ($j -lt $transpose.order[1])
            {
                $transpose.entries[$i * $transpose.order[1] + $j] = $this.entries[$j * $this.order[1] + $i];
                $j += 1;
            }
            $i += 1;
        }
        return $transpose;
    }

    ## Get the matrix with the "i"th row and
    ## the "j"th column removed
    [Matrix] A_i_j([int] $i, [int] $j)
    {
        if ($i -ge $this.order[0] -or
            $j -ge $this.order[1])
        {
            throw "Index out of bounds";
        }
        [Matrix] $result = New-Object Matrix($(New-Object double[](
                                            ($this.order[0] - 1) * ($this.order[1] - 1))), 
                                            @(($this.order[0] - 1), ($this.order[1] - 1)));
        [int] $idx = 0;
        [int] $_i = 0;
        while ($_i -lt $this.order[0])
        {
            [int] $_j = 0;
            while ($_j -lt $this.order[1])
            {
                if ($_i -ne $i -and
                    $_j -ne $j)
                {
                    $result.entries[$idx] = $this.entries[$_i * $this.order[1] + $_j];
                    $idx += 1;
                }
                $_j += 1;
            }
            $_i += 1;
        }
        return $result;
    }

    ## Determinant
    [double] det()
    {
        if ($this.order[0] -ne $this.order[1])
        {
            throw "Determinant can not be evaluated on non-square matrix";
        }
        
        if ($this.order[0] -eq 1)
        {
            return $this.entries[0];
        } elseif ($this.order[0] -eq 2)
        {
            return $this.entries[0] * $this.entries[3] - $this.entries[1] * $this.entries[2];
        }
        [double] $determinant = 0;
        [int] $j = 0;
        while ($j -lt $this.order[1])
        {
            $determinant += [Math]::Pow(-1, $j) * $this.entries[$j] * $this.A_i_j(0, $j).det();
            $j += 1;
        }
        return $determinant;
    }

    ## The cofactor of the a(i, j) entry
    [double] C_i_j([int] $i, [int] $j)
    {
        if ($this.order[0] -ne $this.order[1])
        {
            throw "Determinant can not be evaluated on non-square matrix";
        }
        return [Math]::Pow(-1, $i + $j) * $this.A_i_j($i, $j).det()
    }

    ## Cofactor matrix
    [Matrix] C_matrix()
    {
        [Matrix] $C = New-Object Matrix($(New-Object double[]($this.entries.Count)), $this.order);
        [int] $i = 0;
        while ($i -lt $C.order[0])
        {
            [int] $j = 0;
            while ($j -lt $C.order[1])
            {
                 $C.entries[$i * $C.order[1] + $j] = $this.C_i_j($i, $j);
                 $j += 1;
            }
            $i += 1;
        }
        return $C;
    }

    ## Adjoint
    [Matrix] adj()
    {
        return $this.C_matrix().T()
    }

    ## Inverse
    [Matrix] inverse()
    {
        if ($this.det() -eq 0)
        {
            throw "Singular matrix";
        }
        return [Matrix]::scalar_Multiply($this.adj(), (1 / $this.det()));
    }

    ## Unique equation solver using Cramer's rule
    static [Matrix] solve_Cramer([Matrix] $A, [Matrix] $B)
    {
        if ($A.det() -eq 0)
        {
            throw "Unique solution does not exist";
        } elseif ($B.order[0] -ne $A.order[0] -or
                $B.order[1] -ne 1)
        {
            throw "Incorrect system of linear equation";
        }
        return [Matrix]::matmul($A.inverse(), $B)
    }

    ## Summing compatible matrix with matrix,
    ## vector with vector, or matrix with vector
    static [Matrix] add([Matrix] $a, [Matrix] $b)
    {
        if ($($a.order[0] -eq $b.order[0]) -and
            $($a.order[1] -eq $b.order[1]))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $sum.entries.Count)
            {
                $sum.entries[$i] = $a.entries[$i] + $b.entries[$i];
                $i += 1;
            }
            return $sum;
        } elseif ($($a.order[0] -eq $b.order[0]) -and 
                  $($b.order[1] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    $sum.entries[$i + $a.order[0] * $j] = $a.entries[$i + $a.order[0] * $j] + $b.entries[$i];
                    $j += 1;
                }
                $i += 1;
            }
            return $sum;
        } elseif ($($a.order[1] -eq $b.order[1]) -and 
                  $($b.order[0] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    $sum.entries[$i * $a.order[1] + $j] = $a.entries[$i * $a.order[1] + $j] + $b.entries[$j];
                    $j += 1;
                }
            }
            return $sum;
        } elseif ($($b.order[0] -eq $a.order[0]) -and 
                  $($a.order[1] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $b.entries.Count), $b.order);
            [int] $i = 0;
            while ($i -lt $b.order[0])
            {
                [int] $j = 0;
                while ($j -lt $b.order[1])
                {
                    $sum.entries[$i + $b.order[0] * $j] = $b.entries[$i + $b.order[0] * $j] + $a.entries[$i];
                    $j += 1;
                }
                $i += 1;
            }
            return $sum;
        } elseif ($($b.order[1] -eq $a.order[1]) -and 
                  $($a.order[0] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $b.entries.Count), $b.order);
            [int] $i = 0;
            while ($i -lt $b.order[0])
            {
                [int] $j = 0;
                while ($j -lt $b.order[1])
                {
                    $sum.entries[$i * $b.order[1] + $j] = $b.entries[$i * $b.order[1] + $j] + $a.entries[$j];
                    $j += 1;
                }
            }
            return $sum;
        }
        return $null;
    }

    ## Multiplying compatible matrix with matrix,
    ## vector with vector, or matrix with vector
    static [Matrix] multiply([Matrix] $a, [Matrix] $b)
    {
        if ($($a.order[0] -eq $b.order[0]) -and
            $($a.order[1] -eq $b.order[1]))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $sum.entries.Count)
            {
                $sum.entries[$i] = $a.entries[$i] * $b.entries[$i];
                $i += 1;
            }
            return $sum;
        } elseif ($($a.order[0] -eq $b.order[0]) -and 
                  $($b.order[1] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    $sum.entries[$i + $a.order[0] * $j] = $a.entries[$i + $a.order[0] * $j] * $b.entries[$i];
                    $j += 1;
                }
                $i += 1;
            }
            return $sum;
        } elseif ($($a.order[1] -eq $b.order[1]) -and 
                  $($b.order[0] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    $sum.entries[$i * $a.order[1] + $j] = $a.entries[$i * $a.order[1] + $j] * $b.entries[$j];
                    $j += 1;
                }
            }
            return $sum;
        } elseif ($($b.order[0] -eq $a.order[0]) -and 
                  $($a.order[1] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $b.entries.Count), $b.order);
            [int] $i = 0;
            while ($i -lt $b.order[0])
            {
                [int] $j = 0;
                while ($j -lt $b.order[1])
                {
                    $sum.entries[$i + $b.order[0] * $j] = $b.entries[$i + $b.order[0] * $j] * $a.entries[$i];
                    $j += 1;
                }
                $i += 1;
            }
            return $sum;
        } elseif ($($b.order[1] -eq $a.order[1]) -and 
                  $($a.order[0] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $b.entries.Count), $b.order);
            [int] $i = 0;
            while ($i -lt $b.order[0])
            {
                [int] $j = 0;
                while ($j -lt $b.order[1])
                {
                    $sum.entries[$i * $b.order[1] + $j] = $b.entries[$i * $b.order[1] + $j] * $a.entries[$j];
                    $j += 1;
                }
            }
            return $sum;
        }
        return $null;
    }

    ## Dividing compatible matrix with matrix,
    ## vector with vector, or matrix with vector
    static [Matrix] divide([Matrix] $a, [Matrix] $b)
    {
        if ($($a.order[0] -eq $b.order[0]) -and
            $($a.order[1] -eq $b.order[1]))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $sum.entries.Count)
            {
                if ($b.entries[$i] -eq 0)
                {
                    throw "Division by zero";
                }
                $sum.entries[$i] = $a.entries[$i] / $b.entries[$i];
                $i += 1;
            }
            return $sum;
        } elseif ($($a.order[0] -eq $b.order[0]) -and 
                  $($b.order[1] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    if ($b.entries[$i] -eq 0)
                    {
                        throw "Division by zero";
                    }
                    $sum.entries[$i + $a.order[0] * $j] = $a.entries[$i + $a.order[0] * $j] / $b.entries[$i];
                    $j += 1;
                }
                $i += 1;
            }
            return $sum;
        } elseif ($($a.order[1] -eq $b.order[1]) -and 
                  $($b.order[0] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $a.entries.Count), $a.order);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    if ($b.entries[$j] -eq 0)
                    {
                        throw "Division by zero";
                    }
                    $sum.entries[$i * $a.order[1] + $j] = $a.entries[$i * $a.order[1] + $j] / $b.entries[$j];
                    $j += 1;
                }
            }
            return $sum;
        } elseif ($($b.order[0] -eq $a.order[0]) -and 
                  $($a.order[1] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $b.entries.Count), $b.order);
            [int] $i = 0;
            while ($i -lt $b.order[0])
            {
                [int] $j = 0;
                while ($j -lt $b.order[1])
                {
                    if ($a.entries[$i] -eq 0)
                    {
                        throw "Division by zero";
                    }
                    $sum.entries[$i + $b.order[0] * $j] = $b.entries[$i + $b.order[0] * $j] / $a.entries[$i];
                    $j += 1;
                }
                $i += 1;
            }
            return $sum;
        } elseif ($($b.order[1] -eq $a.order[1]) -and 
                  $($a.order[0] -eq 1))
        {
            [Matrix] $sum = New-Object Matrix($(New-Object double[] $b.entries.Count), $b.order);
            [int] $i = 0;
            while ($i -lt $b.order[0])
            {
                [int] $j = 0;
                while ($j -lt $b.order[1])
                {
                    if ($a.entries[$j] -eq 0)
                    {
                        throw "Division by zero";
                    }
                    $sum.entries[$i * $b.order[1] + $j] = $b.entries[$i * $b.order[1] + $j] / $a.entries[$j];
                    $j += 1;
                }
            }
            return $sum;
        }
        return $null;
    }

    ## Adding a scalar to a matrix
    static [Matrix] scalar_Add([Matrix] $a, [double] $b)
    {
        [Matrix] $c = New-Object Matrix($a.entries.Clone(), $a.order);
        [int] $i = 0;
        while ($i -lt $c.entries.Count)
        {
            $c.entries[$i] += $b;
            $i += 1;
        }
        return $c;
    }

    ## Multiplying a matrix by a scalar
    static [Matrix] scalar_Multiply([Matrix] $a, [double] $b)
    {
        [Matrix] $c = New-Object Matrix($a.entries.Clone(), $a.order);
        [int] $i = 0;
        while ($i -lt $c.entries.Count)
        {
            $c.entries[$i] *= $b;
            $i += 1;
        }
        return $c;
    }

    ## Create a zero matrix with order => (m, n)
    static [Matrix] zero([int[]] $order)
    {
        return New-Object Matrix($(New-Object double[] ($order[0] * $order[1])), $order);
    }

    ## Create a matrix with order => (m, n) and
    ## all the entries are equal to value
    static [Matrix] full([int[]] $order, [double] $value)
    {
        [Matrix] $full = New-Object Matrix($(New-Object double[] ($order[0] * $order[1])), $order);
        [int] $i = 0;
        while ($i -lt $full.entries.Count)
        {
            $full.entries[$i] = $value;
            $i += 1;
        }
        return $full;
    }

    ## Create an identity matrix of order n
    static [Matrix] identity([int] $order)
    {
        [Matrix] $identity = New-Object Matrix($(New-Object double[]($order * $order)), @($order, $order));
        [int] $i = 1;
        while ($i -le $order)
        {
            $identity.entries[$i * $i -1] = 1;
            $i += 1;
        }
        return $identity;
    }

    ## Random matrix
    static [Matrix] random([int[]] $order, [double] $min = 0, [double] $max = 1, [int] $seed = $null) {
        $size = $order[0] * $order[1]
        $rand_entries = @()
        
        if ($null -ne $seed) {
            Get-Random -SetSeed $seed
        }

        for ($i=0; $i -lt $size; $i++) {
            $rand_entries += Get-Random -Minimum $min -Maximum $max
        }

        return [Matrix]::new($rand_entries, $order)
    }

    ## Dot product of the (1 X n)matrix and (n X 1)matrix
    static [double] dot([Matrix] $a, [Matrix] $b)
    {
        if ($a.order[0] -ne 1 -or 
            $b.order[1] -ne 1)
        {
            throw "Matrix have more than one row";
        }
        if ($a.order[1] -ne $b.order[0])
        {
            throw "Dimension mismatch";
        }
        [double] $result = 0;
        [int] $i = 0;
        while ($i -lt $a.order[1])
        {
            $result += $a.entries[$i] * $b.entries[$i];
            $i += 1;
        }
        return $result;
    }

    ## Matrix multiplication on (m X n)matrix and (n X p)matrix
    static [Matrix] matmul([Matrix] $a, [Matrix] $b)
    {
        if ($a.order[1] -ne $b.order[0])
        {
            throw "Dimension mismatch";
        }
        [Matrix] $product = New-Object Matrix($(New-Object double[]($a.order[0] * $b.order[1])), @($a.order[0],$b.order[1]));
        [int] $i = 0;
        while ($i -lt $product.order[0])
        {
            [int] $j = 0;
            while ($j -lt $product.order[1])
            {
                $product.entries[$i * $product.order[1] + $j] = [Matrix]::dot($a.row($i), $b.col($j));
                $j += 1;
            }
            $i += 1;
        }
        return $product;
    }

    ## Matrix padding
    ## Two dimensional convolution
    ## Matrix logarithm
    static [Matrix] log([Matrix] $a, [double] $base)
    {
        [Matrix] $log_a = [Matrix]::zero($a.order);
        [int] $i = 0;
        while ($i -lt $log_a.entries.Count)
        {
            $log_a.entries[$i] = [Math]::Log($a.entries[$i], $base);
            $i += 1;
        }
        return $log_a;
    }

    ## Matrix exponentiation
    static [Matrix] exp([Matrix] $a)
    {
        [Matrix] $exp_a = [Matrix]::zero($a.order);
        [int] $i = 0;
        while ($i -lt $exp_a.entries.Count)
        {
            $exp_a.entries[$i] = [Math]::Exp($a.entries[$i]);
            $i += 1;
        }
        return $exp_a;
    }

    ## Tanh activation
    ## ReLu activation
    ## Sum along a given axis
    static [object] sum([Matrix] $a,[int] $axis = -1)
    {
        if ($axis -eq -1)
        {
            [double] $total = 0;
            [int] $i = 0;
            while ($i -lt $a.entries.Count)
            {
                $total += $a.entries[$i];
                $i += 1;
            }
            return New-Object Matrix(@($total), @(1, 1));

        } elseif ($axis -eq 0)
        {
        [double[]] $result = New-Object double[]($a.order[1]);
        [int] $j = 0;
        while ($j -lt $a.order[1])
        {
            $sum = 0;
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                $sum += $a.entries[$i * $a.order[1] + $j];
                $i += 1;
            }
            $result[$j] = $sum;
            $j += 1;
        }
        return New-Object Matrix($result, @(1, $a.order[1]));
        } elseif($axis -eq 1)
        {
            [double[]] $result = New-Object double[]($a.order[0]);
            [int] $i = 0;
            while ($i -lt $a.order[0])
            {
                [int] $sum = 0;
                [int] $j = 0;
                while ($j -lt $a.order[1])
                {
                    $sum += $a.entries[$i * $a.order[1] + $j];
                    $j += 1;
                }
                $result[$i] = $sum;
                $i += 1;
            }
            return New-Object Matrix($result, @($a.order[0], 1));
        }
        throw "Invalid axis";
    }
}