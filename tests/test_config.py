# tests/test_config.py
import pytest
from src.utils.config import AppConfig

def test_config_load_default():
    config = AppConfig()
    assert config.get_api_key() == ""
    assert config.get_model() == "gpt-4"

def test_config_set_api_key():
    config = AppConfig()
    config.set_api_key("test-key")
    assert config.get_api_key() == "test-key"

def test_config_set_model():
    config = AppConfig()
    config.set_model("gpt-3.5-turbo")
    assert config.get_model() == "gpt-3.5-turbo"
