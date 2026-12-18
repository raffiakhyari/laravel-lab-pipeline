<?php

namespace Tests\Unit;

use App\Services\CalculatorService;
use PHPUnit\Framework\TestCase;

class CalculatorServiceTest extends TestCase
{
    public function test_it_can_add_numbers(): void
    {
        $service = new CalculatorService;

        $this->assertEquals(30, $service->add(10, 20));
    }

    public function test_it_can_multiply_numbers(): void
    {
        $service = new CalculatorService;

        $this->assertEquals(200, $service->multiply(10, 20));
    }
}
