from flask import Flask, request, make_response, send_file

app = Flask(__name__)

@app.route('/', methods=['GET'])
def index():
    print(f"HTTP GET request received at URL: {request.url}") # Prints to the console/terminal where the server is running
    return "Response from the API: check your console for the printed message!"

@app.route('/api/rest', methods=['POST'])
def handle_data():
    data = request.get_json()
    if data:
        print(f"Received JSON data: {data}") # Prints the data to the console
        return f"Data received: {data}", 200
    else:
        print("Received an empty or non-JSON request")
        return "No data received", 400

@app.route('/api/rest/spec', methods=['GET'])
def handle_spec_request():
  file_path = './openapi.txt'
  return send_file(file_path, as_attachment=True) 

if __name__ == '__main__':
    # Run the application
    # The 'debug=True' option provides helpful debugging information in the console
    app.run(debug=True, port=12345)
