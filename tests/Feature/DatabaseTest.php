<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class DatabaseTest extends TestCase
{
    public function test_database_connection_is_working(): void
    {
        $result = DB::select('SELECT version()');

        $this->assertNotEmpty($result);

        $this->assertStringContainsString(
            'PostgreSQL',
            $result[0]->version
        );
    }
}
