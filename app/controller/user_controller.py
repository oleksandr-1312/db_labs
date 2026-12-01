from flask import Blueprint, request, jsonify
import mysql.connector
from app.service.user_service import UserService

user_bp = Blueprint('user_controller', __name__)
service = UserService()

@user_bp.route('/users', methods=['GET'])
def get_users():
    return jsonify(service.get_all())

@user_bp.route('/users', methods=['POST'])
def add_user():
    data = request.json
    service.create_user(data)
    return jsonify({"message": "Користувача успішно додано!"}), 201

@user_bp.route('/users/<int:user_id>', methods=['PUT'])
def update_user(user_id):
    data = request.json
    service.update_user(user_id, data)
    return jsonify({"message": "Дані користувача оновлено!"})

@user_bp.route('/users/<int:user_id>', methods=['DELETE'])
def delete_user(user_id):
    service.delete_user(user_id)
    return jsonify({"message": "Користувача видалено!"})

@user_bp.route('/users/<int:user_id>/playlists', methods=['GET'])
def get_user_playlists(user_id):
    return jsonify(service.get_user_playlists(user_id))

@user_bp.route('/playlists/<int:playlist_id>/songs', methods=['GET'])
def get_playlist_songs(playlist_id):
    return jsonify(service.get_playlist_songs(playlist_id))


@user_bp.route('/procedures/genre', methods=['POST'])
def proc_insert_genre():
    try:
        data = request.json
        service.insert_genre(data['name'])
        return jsonify({"message": f"Жанр '{data['name']}' успішно додано!"}), 201
    except mysql.connector.Error as err:
        return jsonify({"error": err.msg}), 400

@user_bp.route('/procedures/playlist-song', methods=['POST'])
def proc_add_song_to_playlist():
    try:
        data = request.json
        service.add_song_to_playlist(data['playlist_name'], data['song_title'])
        return jsonify({"message": "Пісню успішно додано до плейлиста!"}), 201
    except mysql.connector.Error as err:
        return jsonify({"error": err.msg}), 400

@user_bp.route('/procedures/insert-10-genres', methods=['POST'])
def proc_insert_10_genres():
    service.insert_10_genres()
    return jsonify({"message": "10 жанрів (Noname1..Noname10) успішно додано!"}), 201

@user_bp.route('/procedures/avg-duration', methods=['GET'])
def proc_avg_duration():
    return jsonify(service.get_avg_song_duration())

@user_bp.route('/procedures/split-genres', methods=['POST'])
def proc_split_genres():
    result = service.split_genres_cursor()
    return jsonify(result), 201