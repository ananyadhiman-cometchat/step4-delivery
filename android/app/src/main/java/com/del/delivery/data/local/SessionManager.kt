package com.del.delivery.data.local

import android.content.Context
import com.del.delivery.data.model.User
import com.google.gson.Gson

class SessionManager(context: Context) {

    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private val gson = Gson()

    var token: String?
        get() = prefs.getString(KEY_TOKEN, null)
        set(value) = prefs.edit().putString(KEY_TOKEN, value).apply()

    var cometchatAuthToken: String?
        get() = prefs.getString(KEY_CC_TOKEN, null)
        set(value) = prefs.edit().putString(KEY_CC_TOKEN, value).apply()

    var currentUser: User?
        get() {
            val json = prefs.getString(KEY_USER, null) ?: return null
            return runCatching { gson.fromJson(json, User::class.java) }.getOrNull()
        }
        set(value) {
            prefs.edit().putString(KEY_USER, gson.toJson(value)).apply()
        }

    val isLoggedIn: Boolean get() = token != null

    fun save(token: String, ccToken: String, user: User) {
        this.token = token
        this.cometchatAuthToken = ccToken
        this.currentUser = user
    }

    fun clear() {
        prefs.edit().clear().apply()
    }

    companion object {
        private const val PREFS_NAME = "del_session"
        private const val KEY_TOKEN = "jwt_token"
        private const val KEY_CC_TOKEN = "cc_auth_token"
        private const val KEY_USER = "current_user"
    }
}
