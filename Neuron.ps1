## Adding neccessary libraries

## class   ` Neuron `   that defines a single neuron performing binary classification

class Neuron
{
    [int] $nx;
    hidden [Matrix] $__W;
    hidden [double] $__b;
    hidden [Matrix] $__A;

    Neuron([int] $nx)
    {
        if($nx -lt 1)
        {
            throw "nx must be positive integer";
        }
        $this.nx = $nx;
        $this.__W = [Matrix]::zero(@(1, $this.nx));
        $this.__b = 0.0;
        $this.__A = $null;    
    }

    [Matrix] W()
    {
        return $this.__W;
    }

    [double] b()
    {
        return $this.__b;
    }

    [Matrix] A()
    {
        return $this.__A;
    }

    ## Sigmiod activation
    static [Matrix] sigmoid([Matrix] $z_matrix)
    {
        [Matrix] $activated_Output = [Matrix]::zero($z_matrix.order);
        [int] $i = 0;
        while ($i -lt $z_matrix.entries.Count)
        {
            $activated_Output.entries[$i] = 1 / (1 + [Math]::Exp(-1 * $z_matrix.entries[$i]));
            $i += 1;
        }
        return $activated_Output;
    }

    [Matrix] forward_prop([Matrix] $X)
    {

        if ($X.order[0] -ne $this.__W.order[1])
        {
            throw "Dimension mismatch"
        }
        [Matrix] $z = [Matrix]::scalar_Add([Matrix]::matmul($this.__W, $X), $this.__b);
        $this.__A = [Neuron]::sigmoid($z);
        return $this.__A;
    }

    [double] cost([Matrix] $Y, [Matrix] $A)
    {
        if (($Y.order[0] -ne 1 -or $A.order[0] -ne 1) -or 
            ($Y.order[1] -ne $A.order[1]))
        {
            throw "Dimension mismatch";
        }
        [double] $eps = 1e-8
        [Matrix] $logA = [Matrix]::log([Matrix]::scalar_Add($A, $eps), [Math]::E)
        [Matrix] $log1mA = [Matrix]::log([Matrix]::scalar_Add([Matrix]::scalar_Multiply($A, -1), 1 + $eps), [Math]::E)

        [Matrix] $cost_matrix = [Matrix]::add(
            [Matrix]::multiply($Y, $logA),
            [Matrix]::multiply([Matrix]::scalar_Add([Matrix]::scalar_Multiply($Y, -1), 1), $log1mA)
        )

        return -1 * [Matrix]::sum($cost_matrix, -1).entries[0] / $Y.order[1]
    }

    [hashTable] evaluate([Matrix] $X, [Matrix] $Y)
    {
        $this.forward_prop($X);
        [Matrix] $pred = [Matrix]::zero($this.__A.order);
        [int] $i = 0;
        while ($i -lt $pred.entries.Count)
        {
            if ($this.__A.entries[$i] -ge 0.5)
            {
                $pred.entries[$i] = 1;
            } else
            {
                $pred.entries[$i] = 0;
            }
            
            $i += 1;
        }
        return @{
            pred = $pred;
            cost = $this.cost($Y, $this.__A);
        }; 
    }

    [void] gradient_descent($X, $Y, $A, [double] $alpha = 0.05)
    {
        [Matrix] $dZ = [Matrix]::add($A, [Matrix]::scalar_Multiply($Y, -1))

        [Matrix] $dW = [Matrix]::scalar_Multiply(
        [Matrix]::matmul($dZ, $X.T()),
            1 / $Y.order[1]
        )
        $this.__W = [Matrix]::add($this.__W, [Matrix]::scalar_Multiply($dW, -$alpha))

        [Matrix] $db_matrix = [Matrix]::sum($dZ, -1)   # returns 1x1 matrix
        [double] $db = $db_matrix.entries[0] / $Y.order[1]

    
        $this.__b -= $alpha * $db
    }

    static [double] accuracy([Matrix] $Y, [Matrix] $A)
    {
        if ($Y.order[1] -ne $A.order[1] -or
            $Y.order[0] -ne 1 -or
            $A.order[0] -ne 1)
        {
            throw "Invalid label dimensions";
        }
        [int] $true_positive = 0;
        [int] $i = 0;
        while ($i -lt $Y.entries.Count)
        {
            if ($Y.entries[$i] -eq $A.entries[$i])
            {
                $true_positive += 1;
            }
            $i += 1;
        }
        return $true_positive / $Y.entries.Count;
    }

    [hashTable] train([Matrix] $X, [Matrix] $Y, [int] $iterations, [double] $alpha,[bool] $verbose, [int] $step)
    {
        if ($iterations -le 0)
        {
            throw "Itrations must be positive integer";
        } elseif ($verbose)
        {
            if ($step -le 0 -or $step -gt $iterations)
            {
                throw "Step must be postive integer and less than or equal to iterations";
            }
        }

        [int] $i = 0;
        while ($i -lt $iterations)
        {
            [void] $this.forward_prop($X);
            if ($verbose -and $i % $step -eq 0)
            {
                Write-Host "Cost after $($i) iterations: $($this.cost($Y, $this.__A))";
            }
            $this.gradient_descent($X, $Y, $this.__A, $alpha);
            $i += 1;
        }
        return $this.evaluate($X, $Y);
    }
}