"""Read-only verification after the final SRAM restore."""
from pathlib import Path
import json
import struct
import time
from observe_phase import ROOT, ReadOnly, now, sha, PacedSerial, WinSerial
import network_performance


def main():
    out = ROOT / 'field_reports/L11_final_verification.json'
    assert not out.exists()
    receipt = ROOT / 'field_reports/Restore_GUI_download.json'
    binding = json.loads(receipt.read_text(encoding='utf-8'))
    assert binding['download_status'] == 'PASS'
    assert binding['sha256'] == sha(binding['bit']) == '001c36aed86336521984f7165b616a1e2d17864fe6779e73ab554fc6c41e173a'
    report = {'started_at': now(), 'port': 'COM14', 'baud': 921600,
              'download_receipt_sha256': sha(receipt), 'bit_sha256': binding['sha256'],
              'script_sha256': sha(Path(__file__)), 'status': 'FAIL', 'queries': [],
              'model_Flash_written': False, 'configuration_Flash_written': False,
              'video_version': 'NOT_VERIFIED_AFTER_POWER_EVENT', 'video_reprogrammed': False}
    serial = None
    try:
        serial = PacedSerial(WinSerial('COM14'))
        client = ReadOnly(serial)
        raw = client.transact(1)
        status = struct.unpack('<8I', raw)
        report['queries'].append({'command': '0x01', 'received_at': now(), 'raw_hex': raw.hex()})
        model = (ROOT / 'ai_model/model.bfb').read_bytes()
        assert status[2] == 1 and status[3] == 0 and status[4] == len(model)
        assert status[5] == struct.unpack_from('<I', model, 12)[0] and status[6] == 50000000
        report['model_ready_size_header_crc_match'] = True
        deadline = time.monotonic() + 60
        while time.monotonic() < deadline:
            raw = client.transact(0x0C)
            report['queries'].append({'command': '0x0C', 'received_at': now(), 'raw_hex': raw.hex()})
            record = network_performance.decode(raw)
            if record is not None:
                assert record['profile']['complete'] and not record['profile']['fault']
                report['record'] = record
                report['status'] = 'PASS'
                break
            time.sleep(.2)
        else:
            raise TimeoutError('No completed L11 record; all responses retained')
    except Exception as exc:
        report['error'] = {'type': type(exc).__name__, 'message': str(exc)}
    finally:
        if serial:
            serial.close()
        report['ended_at'] = now()
        out.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'status': report['status'], 'error': report.get('error'),
                      'state': report.get('record', {}).get('profile', {}).get('state')}))
    return 0 if report['status'] == 'PASS' else 1


if __name__ == '__main__':
    raise SystemExit(main())
