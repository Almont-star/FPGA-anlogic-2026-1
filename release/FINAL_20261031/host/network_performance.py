"""Read-only 0x0C query: unchanged LPF1 + two network counters + version 1.

Engine cycles include memory waits. Read/write counts are 16-byte line requests,
not separately measured DDR stall cycles. No query runs inference or writes flash.
"""
from pathlib import Path
from datetime import datetime, timezone, timedelta
import argparse
import json
import struct
import time
import performance
from model_flash import Client, PacedSerial, WinSerial

FIELDS = ('input_prepare_cycles', 'cache_before_cycles', 'descriptor_submit_cycles',
          'completion_wait_cycles', 'cache_after_cycles', 'engine_cycles',
          'useful_macs', 'read_lines', 'write_lines', 'completed_ops')


def decode(raw):
    if len(raw) != 164 or struct.unpack_from('<I', raw, 160)[0] != 1:
        raise ValueError('Expected 164-byte network extension version 1')
    basic = performance.decode(raw[:80])
    counts = struct.unpack_from('<20I', raw, 80)
    if basic is None:
        if any(counts):
            raise ValueError('Uninitialized LPF1 has nonzero network counters')
        return None
    networks = {name: dict(zip(FIELDS, counts[i * 10:(i + 1) * 10]))
                for i, name in enumerate(('detector', 'identity'))}
    for name, stage in (('detector', 'det_network'), ('identity', 'id_network')):
        record = networks[name]
        if sum(record[field] for field in FIELDS[:5]) > basic['cycles'][stage]:
            raise ValueError('Network software segments exceed LPF1 interval')
    if not basic['fault']:
        if networks['detector']['completed_ops'] != 81:
            raise ValueError('Incomplete detector network')
        identity_ran = basic['state'] in (1, 2)
        if identity_ran and networks['identity']['completed_ops'] != 97:
            raise ValueError('Incomplete identity network')
        if not identity_ran and any(networks['identity'].values()):
            raise ValueError('Identity counters present on an early-return path')
    return {'extension_version': 1, 'profile': basic, 'networks': networks,
            'raw_hex': raw.hex()}


def summaries(records):
    basic = performance.summary([r['profile'] for r in records])
    result = {'samples': len(records), 'LPF1': basic, 'networks': {}}
    for name in ('detector', 'identity'):
        result['networks'][name] = {
            field: {'median': performance.statistics.median(r['networks'][name][field] for r in records),
                    'p95': performance.percentile([r['networks'][name][field] for r in records])}
            for field in FIELDS}
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='action', required=True)
    query = sub.add_parser('query'); query.add_argument('--port', required=True)
    collect = sub.add_parser('collect')
    collect.add_argument('--port', required=True); collect.add_argument('--out', type=Path, required=True)
    collect.add_argument('--samples', type=int, default=30); collect.add_argument('--warmup', type=int, default=5)
    collect.add_argument('--deadline', type=float, default=900)
    offline = sub.add_parser('decode'); offline.add_argument('raw', type=Path)
    args = parser.parse_args()
    if args.action == 'decode':
        print(json.dumps(decode(args.raw.read_bytes()), indent=2)); return
    if args.action == 'collect' and (args.samples < 1 or args.warmup < 0 or args.deadline <= 0):
        parser.error('Invalid sample count or deadline')
    serial = None
    stream = None
    try:
        if args.action == 'collect':
            stream = args.out.open('x', encoding='utf-8')
        serial = PacedSerial(WinSerial(args.port)); client = Client(serial)
        if args.action == 'query':
            result = decode(client.transact(0x0C, timeout=45))
        else:
            end = time.monotonic() + args.deadline
            seen = set(); records = []; warm = 0
            while len(records) < args.samples:
                if time.monotonic() > end:
                    raise TimeoutError('Partial raw retained; collection deadline reached')
                event = {'received_at': None}
                try:
                    raw = client.transact(0x0C, timeout=45)
                    event.update(raw_hex=raw.hex(), received_at=datetime.now(timezone(timedelta(hours=8))).isoformat())
                    record = decode(raw)
                    if record is None:
                        event['sample_role'] = 'empty'
                    else:
                        p = record['profile']; key = (p['generation'], p['frame_id'])
                        if key in seen:
                            event['sample_role'] = 'duplicate'
                        else:
                            seen.add(key)
                            if warm < args.warmup:
                                warm += 1; event['sample_role'] = 'warmup'
                            else:
                                records.append(record); event['sample_role'] = 'sample'
                                print(f"{len(records)}/{args.samples} frame={p['frame_id']} state={p['state']}", flush=True)
                except Exception as exc:
                    event['error'] = {'type': type(exc).__name__, 'message': str(exc)}
                    raise
                finally:
                    stream.write(json.dumps(event) + '\n'); stream.flush()
                time.sleep(.2)
            states = sorted({r['profile']['state'] for r in records})
            full = [r for r in records if r['profile']['state'] in (1, 2)]
            result = {'overall': summaries(records),
                      'per_state': {str(s): summaries([r for r in records if r['profile']['state'] == s]) for s in states},
                      'warmup': warm, 'same_scene_ABA_qualified': False,
                      'video_UPD_measured': False, 'engine_cycles_include_memory_wait': True}
            if full: result['full_identity'] = summaries(full)
    finally:
        if serial: serial.close()
        if stream: stream.close()
    print(json.dumps(result, indent=2))


if __name__ == '__main__':
    main()
