import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["playButton", "progressBar", "currentTime", "totalTime", "volumeSlider"]
  static values = { trackId: String }

  connect() {
    this.player = null
    this.deviceId = null
    this.isPlaying = false
  }

  async play() {
    if (!this.player) {
      await this.initializePlayer()
    }

    if (this.player) {
      await this.player.togglePlay()
      this.isPlaying = !this.isPlaying
      this.updatePlayButton()
    }
  }

  async initializePlayer() {
    const token = this.getSpotifyToken()
    if (!token) return

    window.onSpotifyWebPlaybackSDKReady = () => {
      this.player = new Spotify.Player({
        name: "LyricsAI Player",
        getOAuthToken: (cb) => cb(token),
        volume: 0.5
      })

      this.player.addListener("player_state_changed", (state) => {
        this.updatePlayerState(state)
      })

      this.player.connect()
    }

    const script = document.createElement("script")
    script.src = "https://sdk.scdn.co/spotify-player.js"
    document.head.appendChild(script)
  }

  updatePlayerState(state) {
    if (!state) return

    const position = state.position
    const duration = state.duration
    const progress = (position / duration) * 100

    if (this.hasProgressBarTarget) {
      this.progressBarTarget.style.width = `${progress}%`
    }

    if (this.hasCurrentTimeTarget) {
      this.currentTimeTarget.textContent = this.formatTime(position)
    }

    if (this.hasTotalTimeTarget) {
      this.totalTimeTarget.textContent = this.formatTime(duration)
    }
  }

  updatePlayButton() {
    if (!this.hasPlayButtonTarget) return

    if (this.isPlaying) {
      this.playButtonTarget.innerHTML = `<svg class="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M6 4h4v16H6V4zm8 0h4v16h-4V4z"/></svg>`
    } else {
      this.playButtonTarget.innerHTML = `<svg class="w-6 h-6" fill="currentColor" viewBox="0 0 24 24"><path d="M8 5v14l11-7z"/></svg>`
    }
  }

  getSpotifyToken() {
    return document.querySelector('meta[name="spotify-token"]')?.content
  }

  formatTime(ms) {
    const minutes = Math.floor(ms / 60000)
    const seconds = Math.floor((ms % 60000) / 1000)
    return `${minutes}:${seconds.toString().padStart(2, "0")}`
  }
}
