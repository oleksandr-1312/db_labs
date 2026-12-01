from app.dao.user_dao import UserDAO

class UserService:
    def __init__(self):
        self.dao = UserDAO()
        
    def get_all(self):
        return self.dao.get_all_users()
        
    def create_user(self, data):
        self.dao.insert_user(data['username'], data['email'], data['registration_date'])
        
    def update_user(self, user_id, data):
        self.dao.update_user(user_id, data['username'], data['email'])

    def delete_user(self, user_id):
        self.dao.delete_user(user_id)

    def get_user_playlists(self, user_id):
        return self.dao.get_user_playlists(user_id)

    def get_playlist_songs(self, playlist_id):
        return self.dao.get_playlist_songs(playlist_id)

    def insert_genre(self, name):
        self.dao.call_insert_genre(name)

    def add_song_to_playlist(self, playlist_name, song_title):
        self.dao.call_add_song_to_playlist(playlist_name, song_title)

    def insert_10_genres(self):
        self.dao.call_insert_10_genres()

    def get_avg_song_duration(self):
        return self.dao.call_avg_song_duration()

    def split_genres_cursor(self):
        return self.dao.call_split_genres_cursor()