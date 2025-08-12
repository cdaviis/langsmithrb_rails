// Chat controller for Stimulus.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "submitButton"]
  
  connect() {
    // Scroll to bottom of messages on load
    this.scrollToBottom()
    
    // Setup keyboard shortcuts
    this.inputTarget.addEventListener("keydown", this.handleKeyDown.bind(this))
  }
  
  // Handle form submission
  async submit(event) {
    event.preventDefault()
    
    const message = this.inputTarget.value.trim()
    if (!message) return
    
    // Disable input and button during submission
    this.inputTarget.disabled = true
    this.submitButton.disabled = true
    this.submitButton.textContent = "Sending..."
    
    try {
      const form = event.target
      const formData = new FormData(form)
      
      const response = await fetch(form.action, {
        method: form.method,
        body: formData,
        headers: {
          "Accept": "application/json",
          "X-Requested-With": "XMLHttpRequest"
        }
      })
      
      if (response.ok) {
        const data = await response.json()
        
        // Add messages to the chat
        const messagesContainer = document.getElementById("chat-messages")
        messagesContainer.insertAdjacentHTML("beforeend", data.user_message)
        
        // Clear input
        this.inputTarget.value = ""
        
        // Scroll to bottom
        this.scrollToBottom()
        
        // Add assistant message with a slight delay for better UX
        setTimeout(() => {
          messagesContainer.insertAdjacentHTML("beforeend", data.assistant_message)
          this.scrollToBottom()
        }, 500)
      } else {
        const errorData = await response.json()
        alert(`Error: ${errorData.error || "Something went wrong"}`)
      }
    } catch (error) {
      console.error("Error submitting message:", error)
      alert("Failed to send message. Please try again.")
    } finally {
      // Re-enable input and button
      this.inputTarget.disabled = false
      this.submitButton.disabled = false
      this.submitButton.textContent = "Send"
      this.inputTarget.focus()
    }
  }
  
  // Handle keyboard shortcuts
  handleKeyDown(event) {
    // Submit on Enter (without Shift)
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      this.submitButton.click()
    }
  }
  
  // Scroll to the bottom of the messages container
  scrollToBottom() {
    const messagesContainer = document.getElementById("chat-messages")
    messagesContainer.scrollTop = messagesContainer.scrollHeight
  }
}
