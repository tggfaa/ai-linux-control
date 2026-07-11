#!/usr/bin/env python3
"""Backend API server for AI Linux Operator."""

import os
import json
import subprocess
import tempfile
import requests
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

# Store SSH connection info
ssh_config = {}

@app.route('/api/connect', methods=['POST'])
def connect_ssh():
    """Test SSH connection."""
    data = request.json
    host = data.get('host')
    port = data.get('port', 22)
    username = data.get('username')
    password = data.get('password')
    pem_path = data.get('pem_path')

    try:
        cmd = ['ssh', '-o', 'StrictHostKeyChecking=no', '-o', 'ConnectTimeout=10',
               '-p', str(port), f'{username}@{host}', 'echo connected']

        if pem_path:
            cmd = ['ssh', '-o', 'StrictHostKeyChecking=no', '-o', 'ConnectTimeout=10',
                   '-i', pem_path, '-p', str(port), f'{username}@{host}', 'echo connected']

        result = subprocess.run(cmd, capture_output=True, text=True, timeout=15,
                              input=password + '\n' if password else None)

        if result.returncode == 0 and 'connected' in result.stdout:
            ssh_config.update({
                'host': host, 'port': port, 'username': username,
                'password': password, 'pem_path': pem_path
            })
            return jsonify({'status': 'connected'})
        else:
            return jsonify({'status': 'error', 'message': result.stderr or 'Connection failed'}), 400
    except subprocess.TimeoutExpired:
        return jsonify({'status': 'error', 'message': 'Connection timeout'}), 400
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

@app.route('/api/execute', methods=['POST'])
def execute_command():
    """Execute a command via SSH."""
    if not ssh_config:
        return jsonify({'status': 'error', 'message': 'Not connected'}), 400

    data = request.json
    command = data.get('command')
    if not command:
        return jsonify({'status': 'error', 'message': 'No command provided'}), 400

    try:
        cmd = ['ssh', '-o', 'StrictHostKeyChecking=no',
               '-p', str(ssh_config['port']),
               f'{ssh_config["username"]}@{ssh_config["host"]}', command]

        if ssh_config.get('pem_path'):
            cmd = ['ssh', '-o', 'StrictHostKeyChecking=no',
                   '-i', ssh_config['pem_path'],
                   '-p', str(ssh_config['port']),
                   f'{ssh_config["username"]}@{ssh_config["host"]}', command]

        result = subprocess.run(cmd, capture_output=True, text=True, timeout=60,
                              input=ssh_config.get('password') + '\n' if ssh_config.get('password') else None)

        return jsonify({
            'status': 'success',
            'output': result.stdout,
            'error': result.stderr,
            'returncode': result.returncode
        })
    except subprocess.TimeoutExpired:
        return jsonify({'status': 'error', 'message': 'Command timeout'}), 400
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

@app.route('/api/ai', methods=['POST'])
def ai_command():
    """Convert natural language to Linux command using OpenAI-compatible API."""
    data = request.json
    prompt = data.get('prompt')
    api_key = data.get('api_key')
    model = data.get('model', 'gpt-4')
    base_url = data.get('base_url', 'https://api.openai.com/v1')

    if not api_key:
        return jsonify({'status': 'error', 'message': 'API key required'}), 400

    try:
        headers = {
            'Authorization': f'Bearer {api_key}',
            'Content-Type': 'application/json'
        }

        payload = {
            'model': model,
            'messages': [
                {'role': 'system', 'content': 'You are a Linux command assistant. Convert user requests to Linux commands. Return ONLY the command(s) to execute, no explanations. Use markdown code blocks for commands.'},
                {'role': 'user', 'content': prompt}
            ],
            'temperature': 0.7,
            'max_tokens': 1000
        }

        # Support OpenAI-compatible API with custom base URL
        api_url = base_url.rstrip('/') + '/chat/completions'

        response = requests.post(api_url, headers=headers, json=payload, timeout=60)

        if response.status_code == 200:
            result = response.json()
            ai_response = result['choices'][0]['message']['content']
            return jsonify({'status': 'success', 'response': ai_response})
        else:
            return jsonify({'status': 'error', 'message': response.text}), 400
    except Exception as e:
        return jsonify({'status': 'error', 'message': str(e)}), 500

@app.route('/api/disconnect', methods=['POST'])
def disconnect():
    """Disconnect from SSH server."""
    ssh_config.clear()
    return jsonify({'status': 'disconnected'})

@app.route('/api/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok'})

if __name__ == '__main__':
    app.run(host='127.0.0.1', port=8080, debug=False)
