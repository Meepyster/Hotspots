//
//  HotspotsService.swift
//  Hotspot
//
//  Created by Ian Forlemu on 11/10/25.
//

import Foundation

struct Photo: Codable, Identifiable {
  let id: String
  let userId: String
  let locationName: String
  let imageUrl: String
  let title: String?
  let description: String?
  let upvotes: Int
  let downvotes: Int
  let createdAt: String
  var userVote: String?
  
  enum CodingKeys: String, CodingKey {
    case id
    case userId = "user_id"
    case locationName = "location_name"
    case imageUrl = "image_url"
    case title
    case description
    case upvotes
    case downvotes
    case createdAt = "created_at"
    case userVote = "user_vote"
  }
}

struct VoteResponse: Codable {
  let status: String
  let message: String?
  let vote: String?
}

struct UploadResponse: Codable {
  let status: String
  let photo: Photo
}

class HotspotsService {
  static let baseURL = "https://hotspotsapi.onrender.com"
  
  static let userIdKey = "empty"

  static var currentUserId: String {
    return UserDefaults.standard.string(forKey: userIdKey) ?? "unknown_user"
  }
  
  static func fetchUserPhotos() async throws -> [Photo] {
    let targetId = currentUserId
    let url = URL(string: "\(baseURL)/users/\(targetId)/photos?viewer_id=\(currentUserId)")!
    
    do {
      let (data, _) = try await URLSession.shared.data(from: url)
      let decoder = JSONDecoder()
      return try decoder.decode([Photo].self, from: data)
    } catch {
      print("Error fetching user photos: \(error)")
      throw error
    }
  }
  
  static func fetchLocationPhotos(locationName: String) async throws -> [Photo] {
    guard let encodedName = locationName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
      throw URLError(.badURL)
    }
    let url = URL(string: "\(baseURL)/locations/\(encodedName)/photos?viewer_id=\(currentUserId)")!
    
    do {
      let (data, _) = try await URLSession.shared.data(from: url)
      let decoder = JSONDecoder()
      return try decoder.decode([Photo].self, from: data)
    } catch {
      print("Error fetching location photos: \(error)")
      throw error
    }
  }
  
  static func uploadPhoto(image: Data, locationName: String, title: String, description: String, latitude: Double, longitude: Double) async throws -> Photo {
    let targetId = currentUserId
    let url = URL(string: "\(baseURL)/upload")!
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    
    let boundary = "Boundary-\(UUID().uuidString)"
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
    
    var body = Data()
    
    func appendField(_ name: String, value: String) {
      body.append("--\(boundary)\r\n".data(using: .utf8)!)
      body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
      body.append("\(value)\r\n".data(using: .utf8)!)
    }
    
    appendField("user_id", value: targetId)
    appendField("location_name", value: locationName)
    appendField("title", value: title)
    appendField("description", value: description)
    appendField("latitude", value: String(latitude))
    appendField("longitude", value: String(longitude))
    
    body.append("--\(boundary)\r\n".data(using: .utf8)!)
    body.append("Content-Disposition: form-data; name=\"file\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
    body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
    body.append(image)
    body.append("\r\n".data(using: .utf8)!)
    
    body.append("--\(boundary)--\r\n".data(using: .utf8)!)
    
    request.httpBody = body
    
    do {
      let (data, _) = try await URLSession.shared.data(for: request)
      let decoder = JSONDecoder()
      let decoded = try decoder.decode(UploadResponse.self, from: data)
      return decoded.photo
    } catch {
      print("Error uploading photo: \(error)")
      throw error
    }
  }
  
  static func votePhoto(photoId: String, voteType: String) async throws -> VoteResponse {
    let targetId = currentUserId
    let url = URL(string: "\(baseURL)/vote")!
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
    let body: [String: String] = [
      "photo_id": photoId,
      "user_id": targetId,
      "vote_type": voteType
    ]
    
    do {
      request.httpBody = try JSONSerialization.data(withJSONObject: body)
      let (data, _) = try await URLSession.shared.data(for: request)
      let decoder = JSONDecoder()
      print("DEBUG: Upvoted/downvoted photo with uuid: \(currentUserId) ")
      return try decoder.decode(VoteResponse.self, from: data)
    } catch {
      print("Error voting: \(error)")
      throw error
    }
  }
}
