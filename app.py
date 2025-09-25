<<<<<<< HEAD
from flask import Flask, request, jsonify, render_template
from flask_cors import CORS
from src.model_predict import carregar_modelo, prever_nota

app = Flask(__name__)
CORS(app)
modelo, preprocessor = carregar_modelo()

@app.route('/')
def home():
    return render_template('index.html')

@app.route('/predict', methods=['POST'])
def predict():
    dados = request.get_json()
    nota = prever_nota(dados, modelo, preprocessor)
    return jsonify({'nota_prevista': nota})

if __name__ == '__main__':
=======
from flask import Flask, request, jsonify, render_template
from flask_cors import CORS
from src.model_predict import carregar_modelo, prever_nota

app = Flask(__name__)
CORS(app)
modelo, preprocessor = carregar_modelo()

@app.route('/')
def home():
    return render_template('index.html')

@app.route('/predict', methods=['POST'])
def predict():
    dados = request.get_json()
    nota = prever_nota(dados, modelo, preprocessor)
    return jsonify({'nota_prevista': nota})

if __name__ == '__main__':
>>>>>>> c26a36f613dd2c91af66358ec37a4c21017e5379
    app.run(debug=True, port=5000)