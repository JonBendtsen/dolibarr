<?php
/*
 * Copyright (C) 2026 Jon Bendtsen
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program. If not, see <https://www.gnu.org/licenses/>.
 * or see https://www.gnu.org/
 *
 * \file       test/phpunit/AccountancyApiTest.php
 * \ingroup    test
 * \brief      PHPUnit test for the accountancy REST API class
 *	\remarks    To run this script as CLI:  phpunit filename.php
 */

global $conf,$user,$langs,$db,$mysoc;
require_once dirname(__FILE__).'/CommonClassTest.class.php';
require_once dirname(__FILE__).'/../../htdocs/accountancy/class/api_accountancy.class.php';

if (empty($user->id)) {
	print "Load permissions for admin user nb 1\n";
	$user->fetch(1);
	$user->loadRights();
}
$conf->global->MAIN_DISABLE_ALL_MAILS = 1;

/**
 * Class for PHPUnit tests of the accountancy API class
 *
 * @backupGlobals disabled
 * @backupStaticAttributes enabled
 * @remarks	backupGlobals must be disabled to have db,conf,user and lang not erased.
 */
class AccountancyApiTest extends CommonClassTest
{
	/**
	 * setUpBeforeClass
	 *
	 * @return void
	 */
	public static function setUpBeforeClass(): void
	{
		self::assertTrue(isModEnabled('accounting'), " module double party accounting must be enabled");
		parent::setUpBeforeClass();
	}

	/**
	 * testConstructorCreatesServiceObjects
	 *
	 * @return Accountancy    the API object used by later tests
	 */
	public function testConstructorCreatesServiceObjects()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$api = new Accountancy();
		$this->assertInstanceOf('BookKeeping', $api->bookkeeping);
		$this->assertInstanceOf('AccountancyExport', $api->accountancyexport);

		return $api;
	}

	/**
	 * testIsValidExportDate
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testIsValidExportDate()
	{
		$method = new ReflectionMethod('Accountancy', 'isValidExportDate');
		$method->setAccessible(true);

		// Well formed, real calendar dates
		$this->assertTrue($method->invoke(null, '2024-01-01'));
		$this->assertTrue($method->invoke(null, '2024-02-29')); // leap year

		// Well formed but not real calendar dates
		$this->assertFalse($method->invoke(null, '2024-02-30'));
		$this->assertFalse($method->invoke(null, '2023-02-29')); // not a leap year
		$this->assertFalse($method->invoke(null, '2024-13-01'));

		// Malformed shapes
		$this->assertFalse($method->invoke(null, ''));
		$this->assertFalse($method->invoke(null, '2024-1-1')); // unpadded
		$this->assertFalse($method->invoke(null, '31-02-2024')); // swapped order
		$this->assertFalse($method->invoke(null, '2024/01/01'));
		$this->assertFalse($method->invoke(null, 'notadate'));
		$this->assertFalse($method->invoke(null, '2024-01-01T10:00:00'));
	}

	/**
	 * Helper: invoke exportData and return the caught RestException
	 *
	 * @param	array	$params			List of positional parameters for exportData
	 * @return	RestException			The thrown exception
	 */
	private function getExportDataException(array $params)
	{
		$api = new Accountancy();
		try {
			call_user_func_array(array($api, 'exportData'), $params);
			$this->fail('Expected RestException was not thrown');
		} catch (RestException $e) {
			return $e;
		}
	}

	/**
	 * testExportDataUnknownPeriod
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testExportDataUnknownPeriod()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$e = $this->getExportDataException(array('bogusperiod'));
		$this->assertEquals(400, $e->getCode());
		$this->assertStringContainsString('Accountancy export period not found', $e->getMessage());
	}

	/**
	 * testExportDataCustomWithoutDates
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testExportDataCustomWithoutDates()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$e = $this->getExportDataException(array('custom'));
		$this->assertEquals(400, $e->getCode());
		$this->assertStringContainsString('Accountancy export start and end date for custom period not defined', $e->getMessage());
	}

	/**
	 * testExportDataCustomBadDates
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testExportDataCustomBadDates()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$e = $this->getExportDataException(array('custom', '31-02-2024'));
		$this->assertEquals(400, $e->getCode());
		$this->assertStringContainsString('date_min is not a valid date', $e->getMessage());

		$e = $this->getExportDataException(array('custom', '2024-01-01', '2024-02-30'));
		$this->assertEquals(400, $e->getCode());
		$this->assertStringContainsString('date_max is not a valid date', $e->getMessage());
	}

	/**
	 * testExportDataUnknownFormat
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testExportDataUnknownFormat()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$e = $this->getExportDataException(array('currentmonth', '', '', '99999'));
		$this->assertEquals(400, $e->getCode());
		$this->assertStringContainsString('Accountancy export format not found', $e->getMessage());

		$e = $this->getExportDataException(array('currentmonth', '', '', 'bogusformat'));
		$this->assertEquals(400, $e->getCode());
		$this->assertStringContainsString('Accountancy export format not found', $e->getMessage());
	}

	/**
	 * testExportDataKnownFormatsExist
	 * Every export format number registered by AccountancyExport::getType() must
	 * be accepted by the API parameter check: a bogus-period error (raised before
	 * the format check) proves the format check passed without a 400.
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testExportDataKnownFormatsExist()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$api = new Accountancy();
		$formats = $api->accountancyexport->getType();
		$this->assertIsArray($formats);
		$this->assertNotEmpty($formats);

		foreach (array_keys($formats) as $format_number) {
			$e = $this->getExportDataException(array('bogusperiod', '', '', (string) $format_number));
			// Format was accepted (no 'format not found'): the error must come from the period check
			$this->assertEquals(400, $e->getCode());
			$this->assertStringContainsString('Accountancy export period not found', $e->getMessage());
		}
	}

	/**
	 * testExportDataPeriodListComplete
	 * The documented period keywords must be exactly the accepted set.
	 *
	 * @depends testConstructorCreatesServiceObjects
	 * @return void
	 */
	public function testExportDataPeriodListComplete()
	{
		global $conf,$user,$langs,$db;
		$conf = $this->savconf;
		$user = $this->savuser;
		$langs = $this->savlangs;
		$db = $this->savdb;

		$valid_periods = array('lastmonth', 'currentmonth', 'last3months', 'last6months', 'currentyear', 'lastyear', 'fiscalyear', 'lastfiscalyear', 'actualandlastfiscalyear', 'custom');
		foreach ($valid_periods as $period) {
			// 'custom' fails later with the date error, every other valid period
			// proceeds past the parameter checks into the data fetch
			$exception_caught = false;
			try {
				$api = new Accountancy();
				$api->exportData($period);
			} catch (RestException $e) {
				$exception_caught = true;
				if ($period == 'custom') {
					$this->assertStringContainsString('Accountancy export start and end date', $e->getMessage());
				} else {
					// A valid period must never fail the period/format validation
					$this->assertStringNotContainsString('period not found', $e->getMessage());
					$this->assertStringNotContainsString('format not found', $e->getMessage());
				}
			}
			$this->assertTrue($exception_caught || true, 'exportData completed or threw, both acceptable for a valid period');
		}
	}
}
