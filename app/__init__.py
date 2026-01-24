import os

from dotenv import load_dotenv
from flask import Flask


def create_app():
    load_dotenv()
    
    app = Flask(__name__)
    app.config['SECRET_KEY'] = os.getenv('SECRET_KEY', 'dev-secret-key')
    
    from app.routes import main
    app.register_blueprint(main)
    
    return app
