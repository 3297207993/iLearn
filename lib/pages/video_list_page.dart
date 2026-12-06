import 'package:flutter/material.dart';
import 'package:ilearn/models/live_record.dart';
import 'package:ilearn/util/ilearn_api.dart';
import 'video_player_page.dart';

class VideoListPage extends StatefulWidget {
  final String teachClassId;
  final String termId;
  final String courseName;

  const VideoListPage({
    super.key,
    required this.teachClassId,
    required this.termId,
    required this.courseName,
  });

  @override
  State<VideoListPage> createState() => _VideoListPageState();
}

class _VideoListPageState extends State<VideoListPage>
    with WidgetsBindingObserver {
  IlearnApi get _api => IlearnApi.instance;
  List<LiveRecord> _videos = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadVideos();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 从横屏视频页返回、或应用方向/尺寸变化时，强制重建一次，
  // 避免返回后仍按旧的(横屏)尺寸布局，出现“只显示一半”。
  @override
  void didChangeMetrics() {
    if (mounted) setState(() {});
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final videos = await _api.liveAndRecordList(
        widget.teachClassId,
        widget.termId,
      );
      setState(() {
        _videos = videos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = '加载视频列表失败';
        _isLoading = false;
      });
    }
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '--:--';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _getWeekDayName(int day) {
    switch (day) {
      case 1:
        return '周一';
      case 2:
        return '周二';
      case 3:
        return '周三';
      case 4:
        return '周四';
      case 5:
        return '周五';
      case 6:
        return '周六';
      case 7:
        return '周日';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.courseName)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadVideos, child: const Text('重试')),
          ],
        ),
      );
    }
    if (_videos.isEmpty) {
      return const Center(child: Text('暂无录播视频'));
    }
    return RefreshIndicator(
      onRefresh: _loadVideos,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _videos.length,
        itemBuilder: (context, index) => _buildVideoCard(_videos[index]),
      ),
    );
  }

  Widget _buildVideoCard(LiveRecord video) {
    final weekDay = _getWeekDayName(video.currentDay);
    final durationText = _formatDuration(video.videoTimes);

    final isLive = video.isLive;
    final isFinished = video.isFinished;

    Color statusColor;
    String statusText;
    if (isLive) {
      statusColor = Colors.red;
      statusText = '直播中';
    } else if (isFinished) {
      statusColor = Colors.green;
      statusText = '可回看';
    } else {
      statusColor = Colors.orange;
      statusText = '未开始';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    video.liveRecordName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: statusColor, width: 0.5),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _buildInfoChip(Icons.calendar_today, '${video.currentDate} $weekDay'),
                if (video.timeRange.isNotEmpty)
                  _buildInfoChip(Icons.access_time, video.timeRange),
                if (video.section.isNotEmpty)
                  _buildInfoChip(Icons.format_list_numbered, '第${video.section}节'),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                if (video.roomName.isNotEmpty || video.buildingName.isNotEmpty)
                  _buildInfoChip(
                    Icons.room,
                    '${video.buildingName} ${video.roomName}'.trim(),
                  ),
                if (durationText != '--:--')
                  _buildInfoChip(Icons.timer, durationText),
              ],
            ),
            if (video.videoClassMap.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: video.videoClassMap.map((vc) {
                  return Chip(
                    label: Text(
                      vc.videoName,
                      style: const TextStyle(fontSize: 11),
                    ),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: EdgeInsets.zero,
                  );
                }).toList(),
              ),
            ],
            const Divider(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isFinished ? () => _onWatchVideo(video) : null,
                icon: const Icon(Icons.play_circle_outline, size: 20),
                label: Text(isLive ? '直播中' : (isFinished ? '观看录播' : '暂未开始')),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }

  void _onWatchVideo(LiveRecord video) {
    final resourceId = video.resourceId;
    final liveRecordName = video.liveRecordName;
    if (resourceId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('无法获取资源信息')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerPage(
          resourceId: resourceId,
          resourceName: liveRecordName,
        ),
      ),
    );
  }
}